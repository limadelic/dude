require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion'

module Dude
  describe Minion::Bash::Watcher do
    let(:wrapped) { described_class.wrap('ls', 5) }
    let(:end_line) { described_class::END_LINE }
    let(:heredoc) { "cat <<EOF\nhi\nEOF" }
    let(:tail) { "#{heredoc}\n\n#{end_line}" }
    let(:backslash) { described_class.wrap('ls \\', 5) }

    it('starts with the perl line of the seconds') do
      expect(wrapped).to start_with("perl -MTime::HiRes -e '")
    end

    it('gives the seconds and the mark to the perl line') do
      expect(wrapped).to include(" 5 $$ & #{described_class::MARK}\n")
    end

    it('has the sentence of the time up') do
      expect(wrapped).to include(described_class::SENTENCE)
    end

    it('puts an empty line between the command and the end line') do
      expect(wrapped).to include("\nls\n\n#{end_line}")
    end

    it('ends with the end line') do
      expect(wrapped).to end_with(end_line)
    end

    it('keeps the newline of a command that has one') do
      expect(described_class.wrap("ls\n", 5)).to eq(wrapped)
    end

    it('ends a backslash with an empty line') do
      expect(backslash).to include("ls \\\n\n#{end_line}")
    end

    it('keeps a heredoc before the end line') do
      expect(described_class.wrap(heredoc, 5)).to include(tail)
    end
  end
end
