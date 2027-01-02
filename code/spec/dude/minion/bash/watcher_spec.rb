require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion'

module Dude
  describe Minion::Bash::Watcher do
    let(:wrapped) { described_class.wrap('ls', 59) }
    let(:heredoc) { "cat <<EOF\nhi\nEOF" }
    let(:sentence) { 'time is up for this command, take a smaller one' }
    let(:trap) { "trap 'echo \"#{sentence}\" >&2; exit 143' TERM" }
    let(:timer) { '(/opt/dude minion timer 59 $$ >/dev/null 2>&1 &)' }

    let(:bin) { '/opt/dude' }

    before { stub(Env).bin { bin } }

    it('traps TERM, then starts the timer with no pipes') do
      expect(wrapped).to eq "#{trap}\n#{timer}\nls"
    end

    context 'with a path that has a space' do
      let(:bin) { '/my dude' }
      let(:quoted) { '(/my\ dude' }
      subject { wrapped }

      it('quotes the full path for the shell') { is_expected.to include quoted }
    end

    it('keeps the sentence in the watcher') do
      expect(described_class::SENTENCE).to eq sentence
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
