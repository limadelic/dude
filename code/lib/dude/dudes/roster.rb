require_relative '../transcript/dude_registry'
require_relative 'parentage'
require_relative 'roster/cores'
require_relative 'roster/lock'
require_relative 'roster/renamer'
require_relative 'roster/store'

module Dude
  module Dudes
    def self.roster(...) = Roster.new(...)

    class Roster
      DudeRegistry = Transcript::DudeRegistry

      def self.cores(...) = Cores.new(...)

      def initialize(
        path = DudeRegistry.path,
        store: Store.new(path), cores: self.class.cores, lock: Lock.new(path)
      )
        @store = store
        @cores = cores
        @lock = lock
      end

      def add(group, name, row)
        write(group, [name]) { |data| data[group][name] = row }
      end

      def row(group, name)
        @store.read.dig(group, name)
      end

      def claim(group, name, row)
        @lock.hold { claim_locked(group, name, row) }
      end

      def remove(group, name, id = nil)
        write(group, [name]) do |data|
          data[group][name] ||= Parentage.row(name, id)
          data[group][name]['removed'] = true
        end
      end

      def drop(group, name)
        return unless row(group, name)

        @lock.hold { drop_locked(group, name) }
      end

      def restore(group, name)
        write(group, [name]) do |data|
          data[group][name].delete('removed')
          data[group][name].delete('was')
        end
      end

      def mark_was(name, was)
        write('dudes', [name]) do |data|
          row = data['dudes'].delete(name)
          data['dudes'][name] = row.merge('was' => was)
        end
      end

      def move(group, name, dom)
        write(group) { |data| data[group][name]['dom'] = dom }
      end

      def unfork(group, name, home)
        write(group, [name]) do |data|
          row = data[group][name].except('parent', 'fork')
          data[group][name] = row.merge('type' => 'solo', 'home' => home)
        end
      end

      def reseat(group, name, id)
        write(group, [name]) { |data| data[group][name]['id'] = id }
      end

      def rehome(group, names, home)
        write(group, names) do |data|
          names.each { |name| data[group][name]['home'] = home }
        end
      end

      def rename(names, homes)
        write('dudes', [*names.keys, *names.values]) do |data|
          Renamer.new(names, homes).call(data)
        end
      end

      private

      def claim_locked(group, name, row)
        return false if row(group, name)

        change(group, [name]) { |data| data[group][name] = row }
        true
      end

      def drop_locked(group, name)
        return unless row(group, name)
        return @store.discard if only_row?(group, name)

        change(group, [name]) { |data| data[group].delete(name) }
      end

      def only_row?(group, name)
        @store.read.all? do |key, value|
          key == group ? value.keys == [name] : value.empty?
        end
      end

      def write(group, names = [], &edit)
        @lock.hold { change(group, names, &edit) }
      end

      def change(group, names, &edit)
        data = @store.read
        @cores.follow(data, group, names) do
          edit.call(data)
          @store.save(data)
        end
      end
    end
  end
end
