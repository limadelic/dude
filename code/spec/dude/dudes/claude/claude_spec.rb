require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

describe Dude::Dudes::Claude do
  include RR::DSL

  let(:sut) { described_class }
  let(:folder) { '/fixture/dom/fig' }
  let(:arguments) { ['stop', '1a2b3c4d'] }
  let(:unset) do
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:ok) { true }
  let(:status) { Object.new }
  let(:out) { "stopped 1a2b3c4d\n" }
  let(:err) { "" }

  let(:exists) { true }

  before do
    stub(Dir).exist? { exists }
    stub(status).success? { ok }
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', *arguments, chdir: folder
    ) do
      [out, err, status]
    end
  end

  it 'runs claude with the arguments in the folder and no model' do
    mock(Dude::Launch::Child).capture3(
      unset, 'claude', *arguments, chdir: folder
    ) do
      [out, err, status]
    end
    sut.run(*arguments, chdir: folder)
  end

  it 'runs claude in the current folder when none is given' do
    mock(Dude::Launch::Child).capture3(
      unset, 'claude', *arguments, chdir: '.'
    ) do
      [out, err, status]
    end
    sut.run(*arguments)
  end

  it 'returns the output' do
    expect(sut.run(*arguments, chdir: folder)).to eq out
  end

  context 'when the output is US-ASCII' do
    let(:out) { "stopped 1a2b3c4d\n".force_encoding('US-ASCII') }

    it 'returns the output as UTF-8' do
      result = sut.run(*arguments, chdir: folder)
      expect(result.encoding).to eq Encoding::UTF_8
    end
  end

  context 'when the folder does not exist' do
    let(:exists) { false }

    it 'raises that the folder is gone and runs nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.run(*arguments, chdir: folder) }
        .to raise_error(sut::Failed, "no folder #{folder}")
    end
  end

  context 'when claude is not on the PATH' do
    before do
      stub(Dude::Launch::Child).capture3(
        unset, 'claude', *arguments, chdir: folder
      ) do
        raise Errno::ENOENT, 'claude'
      end
    end

    it 'raises Missing' do
      expect { sut.run(*arguments, chdir: folder) }
        .to raise_error(sut::Missing)
    end
  end

  context 'when claude fails' do
    let(:ok) { false }
    let(:out) { "starting\nno room\n" }

    it 'raises the last line that claude printed' do
      expect { sut.run(*arguments, chdir: folder) }
        .to raise_error(sut::Failed, 'no room')
    end

    context 'when the output ends with empty lines' do
      let(:out) { "starting\nno room\n\n" }

      it 'raises the last line that is not empty' do
        expect { sut.run(*arguments, chdir: folder) }
          .to raise_error(sut::Failed, 'no room')
      end
    end
  end

  context 'when the failed line has a non-ASCII character' do
    let(:ok) { false }
    let(:err) { "starting\nfull ⑂\n".force_encoding('US-ASCII') }

    it 'raises the last line that claude printed on stderr' do
      expect { sut.run(*arguments, chdir: folder) }
        .to raise_error(sut::Failed, 'full ⑂')
    end
  end

  context 'when claude fails and writes the message on stderr' do
    let(:ok) { false }
    let(:out) { "" }
    let(:err) { "starting\nno room\n" }

    it 'raises the last line of stderr' do
      expect { sut.run(*arguments, chdir: folder) }
        .to raise_error(sut::Failed, 'no room')
    end
  end
end
