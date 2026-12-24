require_relative 'section_command'
require_relative '../silo/paint'
require_relative '../silo/session_colors'

module Dude
  module Helpers
    class CallerSection < SectionCommand
      private

      def heading(owner)
        colors = Dude::Silo::SessionColors.new([Dude::Silo::Paint.job_of(id)].compact)
        colors.tint(owner, id)
      end
    end
  end
end
