require_relative '../../../env'
require_relative '../../../files'
require_relative '../renamed_row'

module Dude
  module Dudes
    module Moves
      class Trash
        class Rows
          Broken = Files::Broken
          FORK = ' ⑂ '

          def initialize(base = Env.fetch('DUDE_SCRATCH', '/tmp/dude/off'))
            @dir = File.join(base, 'rm')
          end

          def folder(id) = File.join(@dir, id)

          def names = rows.map { |row| row['name'] }

          def rows = all.map(&:last)

          def rename(names, family, homes, agents)
            names.each do |old, new|
              renamer = ->(name) { family.renamed(name, old, new) }
              rename_rows(old, renamer, homes, agents)
            end
          end

          def dom_names(dom)
            doms = all.to_h do |_folder, row|
              [row['name'], row.dig('roster', 'dom')]
            end
            all.filter_map do |_folder, row|
              row['name'] if dom_of(row['name'], row, doms) == dom
            end.uniq
          end

          def newest(name)
            pairs = all.select { |_folder, row| row['name'] == name }
            pairs.max_by { |folder, _row| mtime(folder) }&.first
          end

          def row(name)
            folder = newest(name)
            read(folder)&.dig('roster') if folder
          end

          private

          def all
            Files.entries(@dir).filter_map do |id|
              row = read(folder(id))
              [folder(id), row] if row
            end
          end

          def children(old)
            all.select { |_folder, row| row.dig('roster', 'parent') == old }
          end

          def rename_rows(old, renamer, homes, agents)
            children(old).each do |folder, row|
              save(folder, renamed(row, renamer, homes, agents))
            end
          end

          def renamed(row, renamer, homes, agents)
            row['name'] = renamer.call(row['name'])
            row['roster']['parent'] = renamer.call(row['roster']['parent'])
            row['off'] = renamed_off(row, homes, agents) if row['off']
            row
          end

          def renamed_off(row, homes, agents)
            RenamedRow.new(row['name'], homes, agents).call(row['off'])
          end

          def save(folder, row)
            Files.save(File.join(folder, 'row.json'), row)
          end

          def read(folder)
            Files.json(File.join(folder, 'row.json'))
          rescue Broken
            nil
          end

          def mtime(folder) = Files.mtime(File.join(folder, 'row.json'))

          def dom_of(name, row, doms)
            return row.dig('roster', 'dom') unless name.include?(FORK)

            doms[name.split(FORK).first]
          end
        end
      end
    end
  end
end
