require_relative '../../roster/folders'
require_relative '../../../files'

module Dude
  module Dudes
    module Dom
      module Jobs
        class Pointing
          Folders = Dudes::Roster::Folders

          def self.change(data, group, name, path, homes)
            data[group][name]['path'] = path
            homes.each { |dude, home| data['dudes'][dude]['home'] = home }
          end

          def initialize(rows, registry)
            @rows = rows
            @registry = registry
          end

          def homes(dom)
            @rows.filter_map do |name, row|
              next unless homeless?(row, dom)

              folders = Folders.new(name, row, @registry).all
              home = folders.find { Files.directory?(_1) }
              [name, home] if home
            end.to_h
          end

          private

          def homeless?(row, dom)
            row['dom'] == dom && !row['home'] &&
              !row.key?('parent') && !row.key?('fork')
          end
        end
      end
    end
  end
end
