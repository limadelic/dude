require_relative '../../parentage'

module Dude
  module Dudes
    module Moves
      class Rename
        class Family
          MARK = Parentage::MARK

          def self.renamed(name, old, new)
            return name unless name == old || name.start_with?("#{old}#{MARK}")

            new + name.delete_prefix(old)
          end

          def initialize(name, new_name, rows, live)
            @name = name
            @new = new_name
            @rows = rows
            @live = live
          end

          def names
            @names ||= old_names.to_h do |old|
              [old, self.class.renamed(old, @name, @new)]
            end
          end

          def targets
            { @new => @name }.merge(changed.invert)
          end

          def home
            @rows.dig(@name, 'home') || parentage.parent_row(@name)&.dig('home')
          end

          def shared?
            @rows.any? { |name, row| !names.key?(name) && row['home'] == home }
          end

          def lines
            rest = changed.except(@name).sort.map { |old, new| say(old, new) }
            [say(@name, @new), *rest]
          end

          private

          def say(old, new)
            "#{old} is #{new} now"
          end

          def parentage
            Parentage.new(@rows)
          end

          def changed = names.reject { |old, new| old == new }

          def old_names
            [@name, *all_names.select { |name| fork?(name) }]
          end

          def fork?(name)
            Parentage.new(@rows).parent(name) == @name || marked?(name)
          end

          def marked?(name)
            name.start_with?("#{@name}#{MARK}")
          end

          def all_names
            (@rows.keys + @live.map { |row| row['name'] }).uniq
          end
        end
      end
    end
  end
end
