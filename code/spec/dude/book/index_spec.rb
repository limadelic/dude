require_relative '../../spec_helper'
require_relative '../../../lib/dude/book/index'

describe Dude::Book::Index do
  let(:data) do
    [
      { 'Intro' => ['The human', 'The dude'] },
      { 'Part 1: Solo' => [{ 'Chapter 1: New' => ['Yolo'] }] },
      'Part 2'
    ]
  end
  let(:plain) do
    "- Intro\n  - The human\n  - The dude\n" \
      "- Part 1: Solo\n  - Chapter 1: New\n    - Yolo\n" \
      '- Part 2'
  end

  describe '#call' do
    it 'prints the parts, chapters and topics plain without a tty' do
      expect(described_class.new(data, false).call).to eq(plain)
    end

    it 'bolds the parts and chapters with a tty and leaves the topics plain' do
      expect(described_class.new(data, true).call).to eq(
        "- \e[1mIntro\e[0m\n  - The human\n  - The dude\n" \
        "- \e[1mPart 1: Solo\e[0m\n  - \e[1mChapter 1: New\e[0m\n    - Yolo\n" \
        "- \e[1mPart 2\e[0m"
      )
    end
  end
end
