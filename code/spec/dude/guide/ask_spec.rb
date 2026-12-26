require 'dude/guide/ask'
require 'dude/yolo'

RSpec.describe Dude::Guide::Ask do
  it 'says that Claude starts with no permission prompts' do
    text = 'This starts Claude on your machine with no permission prompts: ' \
           'it changes files and runs commands without asking you. y/n'
    expect(described_class.starts(Dude::Yolo::SKIP)).to eq text
  end

  it 'has words only for the flag that dude yolo uses' do
    expect { described_class.starts('--permission-mode') }
      .to raise_error KeyError
  end
end
