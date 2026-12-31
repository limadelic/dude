module Dude
  module Dudes
    module Talk
      class Order
        def self.delete(id) = "run CronDelete with id #{id}"

        def self.includes?(text, id)
          !id.to_s.empty? &&
            text.match?(/(?<!\w)#{Regexp.escape(delete(id))}(?!\w)/)
        end
      end
    end
  end
end
