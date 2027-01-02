require_relative '../../../terminal'
require_relative '../attempt'
require_relative '../message'
require_relative 'line'
require_relative '../order'
require_relative '../../../claude/agents'
require_relative 'attach'

module Dude
  module Dudes
    module Talk
      module Loops
        class Remove
          Agents = Claude::Agents

          include Attach
          Attempt = Dudes::Talk::Attempt
          Message = Dudes::Talk::Message
          Sender = Order::SENDER

          Error = Class.new(StandardError)

          def initialize(rows) = @rows = rows

          def call(numbers)
            rows = numbers.map { |number| row_for(number) }
            rows.map do |row|
              prompt?(row[0]) ? attach(row[0]) : send_delete(row)
            end
          end

          private

          def row_for(number)
            row = number.is_a?(Integer) && number.positive? && @rows[number - 1]
            row || raise(Error, "no loop #{number}")
          end

          def send_delete(row)
            kind = nil
            sent = Attempt.call(row[0]) { kind = message(row).call }
            return false unless sent

            announce(row, kind)
            true
          end

          def attach(name)
            Terminal.puts "#{name} #{TEXT}"
            false
          end

          def prompt?(name)
            row = live.find { |found| found['name'] == name }
            row && Attach.prompt?(row)
          end

          def live
            @live ||= Agents.new.rows
          end

          def announce(row, kind)
            text = "remove #{row[1]} #{Line.first(row[2])}"
            Terminal.puts Line.fit(
              Message.sent(
                row[0], text,
                kind
              )
            )
          end

          def message(row)
            Message.new(row[0], Order.delete(row[3]), Sender)
          end
        end
      end
    end
  end
end
