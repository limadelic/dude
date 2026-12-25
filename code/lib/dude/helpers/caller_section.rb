require_relative 'section_command'
require_relative '../dudes/paint'
require_relative '../dudes/session_colors'

module Dude
  module Helpers
    class CallerSection < SectionCommand
      private

      def heading(owner)
        colors = Dude::Dudes::SessionColors.new([Dude::Dudes::Paint.job_of(id)].compact)
        colors.tint(owner, id)
      end
    end
  end
end
