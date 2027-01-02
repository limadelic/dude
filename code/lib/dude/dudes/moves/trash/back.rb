require_relative '../../../env'
require_relative '../../../files'
require_relative '../../moves/aside'
require_relative '../../moves/renamed_flags'
require_relative '../../birth/name_taken'
require_relative '../../roster'
require_relative '../../sleep/parked'
require_relative 'rows'
require_relative 'fork/notes'
require_relative 'merge'
require_relative 'fork/local'
require_relative '../../home'
require_relative '../../../claude/transcript/record'

module Dude
  module Dudes
    module Moves
      class Trash
        class Back
          Aside = Dudes::Moves::Aside
          RenamedFlags = Dudes::Moves::RenamedFlags
          NameTaken = Dudes::Birth::NameTaken
          Roster = Dudes::Roster
          Migos = Roster::Migos
          Parked = Dudes::Sleep::Parked
          Rows = Dudes::Moves::Trash::Rows
          ForkNotes = Trash::Fork::Notes
          Kit = Aside::Kit
          Home = Dudes::Home
          ForkLocal = Trash::Fork::Local
          Record = Claude::Transcript::Record

          def initialize(name, registry, kit: Kit.new(registry),
            roster: Roster.new, parked: Parked.new, rows: Rows.new)
            @name, @registry, @kit = name, registry, kit
            @roster, @parked, @rows = roster, parked, rows
          end

          def call
            folder, row = found
            return false unless folder && Back.sessioned?(row['roster']['id'])

            give(folder, row)
            true
          end

          def refused?
            folder, row = found
            !folder.nil? && !Back.sessioned?(row['roster']['id'])
          end

          def self.sessioned?(id) = !id.nil? && Record.new(id).exist?

          private

          def found
            folder = @rows.newest(@name)
            folder ? [folder, Files.json(File.join(folder, 'row.json'))] : []
          end

          def give(folder, row)
            name = name_for(folder, row['roster'])
            back = back_row(folder, name, row['roster'])
            @roster.add('dudes', name, back)
            restore(folder, name, row, back)
            Files.mv(folder, Files.mktmpdir)
          end

          def restore(folder, name, row, back)
            @parked.put(name, parked_row(name, row, back)) if row['off']
            ForkNotes.new(name, back['home'], @roster).back if name == @name
            ForkLocal.new(name).give(folder)
          end

          def parked_row(name, row, back)
            off = row['off']
            return off unless off.key?('flags')

            renamer = RenamedFlags.new(name, homes(row, back), {})
            flags = renamer.call(off['flags'])
            off.merge('flags' => flags)
          end

          def homes(row, back)
            home = row['roster']['home']
            home ? { home => back['home'] } : {}
          end

          def name_for(folder, roster)
            return @name unless taken?(folder, roster)

            Aside.free_name(@name, @registry, [], @kit, roster['home'])
          end

          def taken?(folder, roster)
            @registry.removed.include?(@name) ||
              NameTaken.new(@name, @registry, others(roster)).call ||
              clash?(folder, roster)
          end

          def clash?(folder, roster)
            return false unless moved?(folder)

            Home.taken?(File.join(File.dirname(roster['home']), @name))
          end

          def others(roster)
            @kit.live.reject { |live| live['sessionId'] == roster['id'] }
          end

          def back_row(folder, name, roster)
            row = roster.merge('removed' => true)
            row = carry(folder, name, row) if moved?(folder)
            row = Migos.keep(row, @registry.roster.keys)
            name == @name ? row : row.merge('was' => @name)
          end

          def moved?(folder) = Files.exist?(File.join(folder, 'home'))

          def carry(folder, name, row)
            to = File.join(File.dirname(row['home']), name)
            Files.mkdir_p(File.dirname(to))
            Merge.new(to, folder).call
            Files.mv(File.join(folder, 'home'), to)
            row.merge('home' => to)
          end
        end
      end
    end
  end
end
