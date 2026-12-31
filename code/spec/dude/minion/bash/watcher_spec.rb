require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion'

module Dude
  describe Minion::Bash::Watcher do
    let(:wrapped) { described_class.wrap('ls', 5) }
    let(:heredoc) { "cat <<EOF\nhi\nEOF" }

    it('starts the watcher in a subshell') do
      expect(wrapped).to start_with("(perl -MTime::HiRes -e '")
    end

    it('gives the seconds and the pid of the shell to the perl line') do
      expect(wrapped).to include(" 5 $$ &)\n")
    end

    it('has the sentence of the time up') do
      expect(wrapped).to include(described_class::SENTENCE)
    end

    it('puts the command right after the watcher line') do
      expect(wrapped).to end_with(" 5 $$ &)\nls")
    end

    it('keeps the newline of a command that has one') do
      expect(described_class.wrap("ls\n", 5)).to end_with("\nls\n")
    end

    it('keeps a backslash at the end') do
      expect(described_class.wrap('ls \\', 5)).to end_with("\nls \\")
    end

    it('keeps a heredoc') do
      expect(described_class.wrap(heredoc, 5)).to end_with("\n#{heredoc}")
    end
  end
end
