require_relative '../../../usage/band'
require_relative 'format'

module Dude
  module Interface
    class Bar
      module Line
        class DudeList
          include Format
          Band = Usage::Band

          def initialize(share, registry)
            @share = share
            @registry = registry
          end

          def call
            emojis = emoji_list(hottest)
            emojis.join
          end

          private

          def hottest
            @share.dudes.select { |id| hot?(id) }
          end

          def hot?(dude_id)
            return false if dude_id == 'other'

            ratio = @share.ratio(dude_id)
            ratio && ratio >= 2.0
          end

          def emoji_list(hot_dudes)
            dude_names = names_of(hot_dudes)
            emojis = emojis_of(dude_names)
            emojis.length <= 6 ? emojis : cap_emojis(emojis)
          end

          def emojis_of(dude_names)
            dude_names.each_with_object([]) do |name, list|
              add_emoji(name, list)
            end
          end

          def add_emoji(name, list)
            emoji = @registry.emoji(name) || return
            list << format_emoji(emoji, band_for(@registry.dude_id(name)))
          end

          def cap_emojis(emojis)
            displayed = emojis.slice(0, 6)
            displayed << "+#{emojis.length - 6}"
          end

          def band_for(dude_id)
            ratio = @share.ratio(dude_id)
            Band.new(ratio, @share.active_count).color
          end

          def names_of(hot_dude_ids)
            all_dudes = @registry.roster
            all_dudes.select do |_, data|
              hot_dude_ids.include?(data.dig('id'))
            end.keys
          end

          def format_emoji(emoji, band)
            bg = band == :yellow ? COLORS[:bg_yellow] : COLORS[:bg_red]
            "#{bg}#{emoji}#{COLORS[:reset]}"
          end
        end
      end
    end
  end
end
