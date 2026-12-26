require 'fileutils'
require 'json'
require 'tmpdir'
require_relative '../transcript/dude_registry'
require_relative '../local/locals'
require_relative 'parentage'

module Dude
  module Dudes
    class Roster
      def initialize(path = Transcript::DudeRegistry.path)
        @path = path
      end

      def add(group, name, row)
        write(group, [name]) { |data| data[group][name] = row }
      end

      def remove(group, name, id = nil)
        write(group, [name]) do |data|
          data[group][name] ||= Parentage.row(name, id, data[group])
          data[group][name]['removed'] = true
        end
      end

      def drop(group, name)
        return unless read.dig(group, name)
        return FileUtils.mv(@path, Dir.mktmpdir) if only_row?(group, name)

        write(group, [name]) { |data| data[group].delete(name) }
      end

      def restore(group, name)
        write(group, [name]) do |data|
          data[group][name].delete('removed')
          data[group][name].delete('was')
        end
      end

      def mark_was(name, was)
        write('silos', [name]) do |data|
          row = data['silos'].delete(name)
          data['silos'][name] = row.merge('was' => was)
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

      def rehome(group, names, home)
        write(group, names) do |data|
          names.each { |name| data[group][name]['home'] = home }
        end
      end

      def rename(names, homes)
        write('silos', [*names.keys, *names.values]) do |data|
          data['silos'] = renamed_dudes(data['silos'], names, homes)
          data['doms'].each_value { |row| renamed_don(row, names) }
        end
      end

      private

      def only_row?(group, name)
        read.all? do |key, value|
          key == group ? value.keys == [name] : value.empty?
        end
      end

      def renamed_dudes(dudes, names, homes)
        dudes.to_h do |name, row|
          [names.fetch(name, name), renamed_row(name, row, names, homes)]
        end
      end

      def renamed_row(name, row, names, homes)
        row['parent'] = names[row['parent']] if names.key?(row['parent'])
        row['home'] = homes[row['home']] if homes.key?(row['home'])
        renamed_fork(name, row, names) if row.key?('fork')
        row
      end

      def renamed_fork(name, row, names)
        row['fork'] = fork_of(names[name]) if names.key?(name)
      end

      def fork_of(name)
        name.split(Parentage::MARK, 2).last
      end

      def renamed_don(row, names)
        row['don'] = names[row['don']] if names.key?(row['don'])
      end

      def write(group, names = [])
        data = read
        before = parents(data[group], names)
        yield data
        save(data)
        regenerate(before | parents(data[group], names), data['silos'])
      end

      def regenerate(cores, dudes)
        cores.each { |core| Local::Locals.new(core, dudes).call }
      end

      def read
        JSON.load_file(@path)
      rescue Errno::ENOENT
        { 'doms' => {}, 'silos' => {} }
      end

      def save(data)
        FileUtils.mkdir_p(File.dirname(@path))
        temp = "#{@path}.tmp"
        File.write(temp, JSON.pretty_generate(data))
        File.rename(temp, @path)
      end

      def parents(rows, names)
        names.filter_map { |name| rows.dig(name, 'parent') }.uniq
      end
    end
  end
end
