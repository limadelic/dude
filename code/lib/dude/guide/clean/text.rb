module Dude
  module Guide
    class Clean
      class Text
        ENTITY = /&(?:#x(\h+)|#(\d+)|(amp|lt|gt|quot|apos));?/i
        NAMED = {
          'amp' => '&', 'lt' => '<', 'gt' => '>', 'quot' => '"', 'apos' => "'"
        }
        CONTROL = /[\x00-\x08\x0b-\x1f\x7f]/
        ESCAPE = {
          '&' => '&amp;', '<' => '&lt;', '>' => '&gt;', '"' => '&quot;',
          "'" => '&#39;'
        }

        def self.value(text)
          text.gsub(ENTITY) { char(Regexp.last_match) }.gsub(CONTROL, '')
        end

        def self.plain(text) = value(text).gsub(/[&<>"']/, ESCAPE)

        def self.char(match)
          return NAMED[match[3].downcase] if match[3]

          code = match[1] ? match[1].hex : match[2].to_i
          valid?(code) ? [code].pack('U') : ''
        end

        def self.valid?(code)
          code.between?(1, 0x10FFFF) && !code.between?(0xD800, 0xDFFF)
        end
      end
    end
  end
end
