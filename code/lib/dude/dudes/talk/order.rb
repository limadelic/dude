require_relative 'message'

module Dude
  module Dudes
    module Talk
      class Order
        Sender = Message::SENDER
        LEAD = 'Another Claude session sent a message:'
        OPEN = '<cross-session-message'
        FROM = /\A(?:#{LEAD}\n)?#{OPEN}\s[^>]*\sfrom-name="#{Sender}"/

        def self.delete(id) = "run CronDelete with id #{id}"

        def self.from_shell?(text) = FROM.match?(text)

        def self.includes?(text, id)
          !id.to_s.empty? && from_shell?(text) &&
            text.match?(/(?<!\w)#{Regexp.escape(delete(id))}(?!\w)/)
        end
      end
    end
  end
end
