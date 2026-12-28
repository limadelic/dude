require_relative '../../spec_helper'
require 'dude/pomo/launcher'

module Dude
  module Pomo
    class Launcher
      describe Launcher do
        before { mock(Shell).background(NAME) }

        it('starts the timer in the background') do
          described_class.new.start { nil }
        end
      end
    end
  end
end
