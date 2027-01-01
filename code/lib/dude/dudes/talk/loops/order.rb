module Dude
  module Dudes
    module Talk
      module Loops
        class Order
          SENDER = 'loops'
          LEAD = 'Another Claude session sent a message:'
          OPEN = '<cross-session-message'
          FROM = /\A(?:#{LEAD}\n)?#{OPEN}\s[^>]*\sfrom-name="#{SENDER}"/

          def self.delete(id) = "run CronDelete with id #{id}"

          def self.from_order?(text) = FROM.match?(text)

          def self.includes?(text, id)
            !id.to_s.empty? && from_order?(text) &&
              text.match?(/(?<!\w)#{Regexp.escape(delete(id))}(?!\w)/)
          end
        end
      end
    end
  end
end
