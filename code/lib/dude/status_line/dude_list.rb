require_relative '../transcript/band'
require_relative 'format'

module Dude
  module StatusLine
    class DudeList
      include Dude::StatusLine::Format
      COLORS = Dude::StatusLine::Format::COLORS

      def initialize(dude_usage, registry)
        @dude_usage = dude_usage
        @registry = registry
      end

      def call
        hot_dudes = find_hot_dudes
        return '' if hot_dudes.empty?

        emojis = build_emoji_list(hot_dudes)
        emojis.join
      end

      private

      def find_hot_dudes
        all_dudes = @dude_usage
          .instance_variable_get(:@sessions_to_dudes)
          .values.uniq

        hot_dudes = all_dudes.select { |id| hot?(id) }
        hot_dudes.sort_by { |dude_id| @dude_usage.cost(dude_id) }.reverse
      end

      def hot?(dude_id)
        return false if dude_id.nil? || dude_id == 'other'

        cost = @dude_usage.cost(dude_id)
        return false if cost == 0

        ratio = @dude_usage.ratio(dude_id)
        ratio && ratio >= 2.0
      end

      def build_emoji_list(hot_dudes)
        dude_names = find_dude_names(hot_dudes)
        emojis = collect_emojis(dude_names)
        emojis.length <= 6 ? emojis : cap_emojis(emojis)
      end

      def collect_emojis(dude_names)
        dude_names.each_with_object([]) { |name, list| add_emoji(name, list) }
      end

      def add_emoji(name, list)
        emoji = @registry.emoji(name) || return
        band_color = band_for(@registry.dude_id(name))
        list << format_emoji(emoji, band_color) if band_color
      end

      def cap_emojis(emojis)
        displayed = emojis.slice(0, 6)
        displayed << "+#{emojis.length - 6}"
      end

      def band_for(dude_id)
        ratio = @dude_usage.ratio(dude_id)
        Dude::Transcript::Band.new(ratio, @dude_usage.active_count).color
      end

      def find_dude_names(hot_dude_ids)
        all_dudes = @registry.instance_variable_get(:@roster)
        all_dudes.select do |_, data|
          hot_dude_ids.include?(data&.dig('id'))
        end.keys
      end

      def format_emoji(emoji, band)
        bg = band == :yellow ? COLORS[:bg_yellow] : COLORS[:bg_red]
        "#{bg}#{emoji}#{COLORS[:reset]}"
      end
    end
  end
end
