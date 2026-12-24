require 'json'
require_relative 'format'
require_relative 'status_file'

module Dude
  module StatusLine
    class Dudes
      include Dude::StatusLine::Format

      def initialize(session_data, dudes_data, dude_dir, context_percentage)
        @session = parse_session(session_data)
        @dudes = dudes_data || []
        @dude_dir = dude_dir
        @context_percentage = context_percentage
      end

      def to_s
        return '' if @dudes.empty?

        @dudes.map { |dude| render_dude(dude) }.join(' ')
      end

      def tick
        status = StatusFile.load(@dude_dir)
        status['color'] = color_name_for_percentage(@context_percentage)
        StatusFile.save(@dude_dir, status) if Dir.exist?(@dude_dir)
        base
      end

      private

      def base
        status = StatusFile.load(StatusFile.home)
        bases = status['base'].is_a?(Hash) ? status['base'] : {}
        return bases[session_id] if kept_base?(bases)
        return 0 if @context_percentage.zero?

        store_base(status, bases)
      end

      def kept_base?(bases)
        return false unless bases.key?(session_id)

        @context_percentage.zero? || bases[session_id] <= @context_percentage
      end

      def store_base(status, bases)
        StatusFile.save(
          StatusFile.home,
          status.merge('base' => bases.merge(session_id => @context_percentage))
        )
        @context_percentage
      end

      def session_id
        @session['session_id']
      end

      def parse_session(session_data)
        return session_data unless session_data.is_a?(String)

        JSON.parse(session_data) rescue {}
      end

      def render_dude(dude)
        sup = dude.is_abiding? ? (dude.messages || 0) : 'ˣ'
        color = color_for_pct(dude.context || 0)
        emoji_group(dude.icon, sup, dude.is_current?, color)
      end

      def color_name_for_percentage(percentage)
        case percentage
        when 0..32 then 'green'
        when 33..66 then 'yellow'
        else 'red'
        end
      end
    end
  end
end
