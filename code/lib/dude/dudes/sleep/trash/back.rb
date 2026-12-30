require_relative '../../../env'
require_relative '../../../files'
require_relative '../../moves/aside'
require_relative '../../birth/name_taken'
require_relative '../../roster'
require_relative '../parked'
require_relative 'rows'

module Dude
  module Dudes
    module Sleep
      class Trash
        class Back
          Aside = Dudes::Moves::Aside
          NameTaken = Dudes::Birth::NameTaken
          Roster = Dudes::Roster
          Parked = Dudes::Sleep::Parked
          Rows = Dudes::Sleep::Trash::Rows
          Kit = Aside::Kit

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
            @roster.add('dudes', name, back_row(folder, name, row['roster']))
            @parked.put(name, row['off']) if row['off']
            Files.mv(folder, Files.mktmpdir)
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

            Files.exist?(File.join(File.dirname(roster['home']), @name))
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
            Files.mv(File.join(folder, 'home'), to)
            row.merge('home' => to)
          end
        end
      end
    end
  end
end
