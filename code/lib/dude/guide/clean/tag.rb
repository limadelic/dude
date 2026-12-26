module Dude
  module Guide
    class Clean
      class Tag
        HEAD = /<[a-zA-Z][a-zA-Z0-9]*(?=[\s\/>])/
        CLOSE = %r{[\s/]*>}
        ATTR = /[\s\/]*([^\s"'<>\/=]+)
          (?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'<>=`]+)))?/x

        attr_reader :name, :pairs

        def self.parse(scanner)
          head = scanner.scan(HEAD) or return
          pairs = attributes(scanner) or return
          new(head[1..].downcase, pairs)
        end

        def self.attributes(scanner)
          pairs = []
          pairs << (attribute(scanner) or return) until scanner.skip(CLOSE)
          pairs
        end

        def self.attribute(scanner)
          return unless scanner.scan(ATTR)

          [scanner[1].downcase, scanner[2] || scanner[3] || scanner[4] || '']
        end

        def initialize(name, pairs)
          @name = name
          @pairs = pairs
        end
      end
    end
  end
end
