require_relative '../../../env'
require_relative '../../../files'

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

          def rename(names, family)
            names.each do |old, new|
              all.each { |folder, row| child(folder, row, old, new, family) }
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

          def child(folder, row, old, new, family)
            return unless row.dig('roster', 'parent') == old

            row['name'] = family.new(old, new, {}, []).renamed(row['name'])
            row['roster']['parent'] = new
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
