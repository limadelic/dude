module Dude
  class Compact
    class Ruling
      STAMP = /\A([A-Z][a-z]{2} \d{1,2}) \d{1,2}:\d{2} [AP]M /

      def self.line(row)
        match = STAMP.match(row.to_s)
        "- #{match[1]}, the human: \"#{match.post_match}\"" if match
      end
    end
  end
end
