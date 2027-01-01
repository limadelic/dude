require_relative '../../../env'
require_relative '../../../files'
require_relative '../../moves/aside'
require_relative '../../moves/renamed_flags'
require_relative '../../birth/name_taken'
require_relative '../../roster'
require_relative '../../sleep/parked'
require_relative 'rows'
require_relative 'fork_files'
require_relative 'merge'
require_relative 'fork_local'
require_relative '../../home'
require_relative '../../parentage'

module Dude
  module Dudes
    module Moves
      class Trash
        class Back
          Aside = Dudes::Moves::Aside
          RenamedFlags = Dudes::Moves::RenamedFlags
          NameTaken = Dudes::Birth::NameTaken
          Roster = Dudes::Roster
          Parked = Dudes::Sleep::Parked
          Rows = Dudes::Moves::Trash::Rows
          ForkFiles = Trash::ForkFiles
          Kit = Aside::Kit
          Home = Dudes::Home
          ForkLocal = Trash::ForkLocal
          Parentage = Dudes::Parentage
          MARK = Parentage::MARK

          def initialize(name, registry, kit: Kit.new(registry),
            roster: Roster.new, parked: Parked.new, rows: Rows.new)
            @name, @registry, @kit = name, registry, kit
            @roster, @parked, @rows = roster, parked, rows
          end

          def call
            folder = @rows.newest(@name)
            return false unless folder

            give(folder, Files.json(File.join(folder, 'row.json')))
            true
          end

          private

          def give(folder, row)
            name = name_for(folder, row['roster'])
            back = back_row(folder, name, row['roster'])
            @roster.add('dudes', name, back)
            restore(folder, name, row, back)
            Files.mv(folder, Files.mktmpdir)
          end

          def give_local(name, folder)
            parent, fork = name.split(MARK, 2)
            return unless fork

            home = @roster.row('dudes', parent)&.dig('home')
            ForkLocal.new(home).give(fork, folder) if home
          end

          def restore(folder, name, row, back)
            @parked.put(name, parked_row(name, row, back)) if row['off']
            ForkFiles.new(name, back['home'], @roster).back if name == @name
            give_local(name, folder)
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
