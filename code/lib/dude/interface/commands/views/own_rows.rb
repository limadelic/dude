require_relative '../../../refusal'

module Dude
  module Interface
    module Commands
      module Views
        class OwnRows
          HUMAN = 'or the human cuts it'

          def initialize(owner, rows)
            @owner = owner
            @rows = rows
          end

          def numbers
            return every if @owner.nil? || own.empty?

            own
          end

          def check(numbers)
            return if @owner.nil?

            number = numbers.find { |found| other?(found) }
            raise Refusal, refusal(number) if number
          end

          private

          def every = (1..@rows.size).to_a

          def own
            @rows.filter_map.with_index(1) do |row, number|
              number if row.first == @owner
            end
          end

          def other?(number)
            row = row_of(number)
            row && row.first != @owner
          end

          def refusal(number)
            name = row_of(number).first
            "nag #{number} belongs to #{name}, #{how(name)}"
          end

          def how(name)
            return 'cut your own with: dude nags off' unless own.empty?

            "only #{name} #{HUMAN}"
          end

          def row_of(number)
            @rows[number - 1] if number.is_a?(Integer) && number.positive?
          end
        end
      end
    end
  end
end
