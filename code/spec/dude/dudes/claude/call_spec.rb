require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/claude'

describe Dude::Dudes::Claude::Call do
  include RR::DSL

  let(:child) { Object.new }
  let(:folder) { '/fixture/dom/fig' }
  let(:unset) do
    { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
  end
  let(:command) { [unset, 'claude', 'stop', '1a2b3c4d'] }
  let(:status) { Object.new }
  let(:ok) { true }
  let(:exists) { true }
  let(:out) { "stopped 1a2b3c4d\n" }
  let(:err) { '' }
  let(:sut) { described_class.new(child) }
  let(:result) { sut.run('stop', '1a2b3c4d', chdir: folder) }
  let(:failed) { Dude::Dudes::Claude::Failed }

  before do
    stub(child).folder?(folder) { exists }
    stub(status).success? { ok }
    stub(child).capture3(*command, chdir: folder) { [out, err, status] }
  end

  it 'runs claude in the folder with no model and returns the output' do
    expect(result).to eq "stopped 1a2b3c4d\n"
  end

  context 'when no folder is given' do
    let(:folder) { '.' }
    let(:result) { sut.run('stop', '1a2b3c4d') }

    it 'runs claude in the current folder' do
      expect(result).to eq "stopped 1a2b3c4d\n"
    end
  end

  context 'when no child is given' do
    let(:sut) { described_class.new }

    before do
      mock(Dude::Launch::Child).folder?(folder) { true }
      mock(Dude::Launch::Child).capture3(*command, chdir: folder) do
        [out, err, status]
      end
    end

    it('runs claude through the real child') { expect(result).to eq out }
  end

  context 'when the folder is empty' do
    let(:folder) { nil }
    let(:exists) { false }

    it('checks no folder') { expect(result).to eq "stopped 1a2b3c4d\n" }
  end

  context 'when the output is US-ASCII' do
    let(:out) { "stopped 1a2b3c4d\n".dup.force_encoding('US-ASCII') }

    it 'returns the output as UTF-8' do
      expect(result.encoding).to eq Encoding::UTF_8
    end
  end

  context 'when claude succeeds with a warning on stderr' do
    let(:err) { "warning: slow start\n" }

    it('returns the output') { expect(result).to eq out }
  end

  context 'when the folder does not exist' do
    let(:exists) { false }

    before { dont_allow(child).capture3 }

    it 'raises that the folder is gone and runs nothing' do
      expect { result }.to raise_error(failed, "no folder #{folder}")
    end
  end

  context 'when claude is not on the PATH' do
    before do
      stub(child).capture3(*command, chdir: folder) { raise Errno::ENOENT }
    end

    it 'raises Missing' do
      expect { result }.to raise_error(Dude::Dudes::Claude::Missing)
    end
  end

  context 'when claude fails' do
    let(:ok) { false }
    let(:out) { "starting\nno room\n" }

    it 'raises the last line that claude printed' do
      expect { result }.to raise_error(failed, 'no room')
    end

    it 'keeps all that claude printed' do
      expect { result }.to raise_error { expect(_1.all).to eq out }
    end

    context 'when the message has spaces around it' do
      let(:out) { '' }
      let(:err) { "  no room  \n" }

      it('trims spaces') { expect { result }.to raise_error(failed, 'no room') }
    end

    context 'when the output ends with empty lines' do
      let(:out) { "starting\nno room\n\n" }

      it 'raises the last line that is not empty' do
        expect { result }.to raise_error(failed, 'no room')
      end
    end

    context 'when the message is on stderr' do
      let(:out) { "Workspace not trusted.\n" }
      let(:err) { "starting\nwarning: slow start\n" }

      it 'raises the last line of stderr' do
        expect { result }.to raise_error(failed, 'warning: slow start')
      end

      it 'keeps stdout and stderr' do
        expect { result }.to raise_error { expect(_1.all).to eq out + err }
      end
    end

    context 'when stderr has a non-ASCII character' do
      let(:out) { '' }
      let(:err) { "starting\nfull ⑂\n".dup.force_encoding('US-ASCII') }

      it 'raises the line as UTF-8' do
        expect { result }.to raise_error(failed, 'full ⑂')
      end
    end
  end
end
