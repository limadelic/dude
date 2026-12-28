require_relative '../../lib/ship'

describe Ship::Shell do
  include RR::DSL

  let(:shell) { Object.new }
  let(:sut) { described_class.new('host', shell: shell) }
  let(:link) { Ship::Shell::LINK }
  let(:ssh) { ['ssh', '-n', *link, 'host'] }
  let(:scp) { ['scp', '-q', *link, 'duder.gem', 'host:/tmp/'] }
  let(:out) { "a\n" }
  let(:good) { true }

  def answer(text) = [text, status]

  def status
    Object.new.tap do |status|
      stub(status).success? { good }
      stub(status).exitstatus { good ? 0 : 1 }
    end
  end

  describe '#run' do
    before { stub(shell).capture2e('ls') { answer(out) } }

    it('gives the output') { expect(sut.run('list', 'ls')).to eq out }

    context 'when the command fails' do
      let(:good) { false }
      let(:message) { "list failed, exit 1\na\n" }

      before { mock(terminal).abort(message) { raise SystemExit } }

      it('aborts') do
        expect { sut.run('list', 'ls') }.to raise_error(SystemExit)
      end
    end
  end

  describe '#run with options' do
    before { mock(shell).capture2e('ls', chdir: '/x') { answer('') } }

    it('passes the options') { sut.run('list', 'ls', chdir: '/x') }
  end

  describe 'the default shell' do
    let(:plain) { described_class.new('host') }

    before { mock(Dude::Shell).capture2e('ls') { answer(out) } }

    it('runs through Dude::Shell') { expect(plain.run('list', 'ls')).to eq out }
  end

  describe '#there' do
    let(:line) { 'zsh -lic dude\ help' }

    before { mock(shell).capture2e(*ssh, line) { answer(out) } }

    it('runs it') { expect(sut.there('help', 'dude help')).to eq out }

    context 'when the proof fails' do
      let(:good) { false }
      let(:message) { "help failed, exit 1\na\n" }

      before { mock(terminal).abort(message) { raise SystemExit } }

      it('aborts') do
        expect { sut.there('help', 'dude help') }.to raise_error(SystemExit)
      end
    end
  end

  describe '#there with a failed gem install' do
    let(:good) { false }
    let(:step) { 'gem install' }
    let(:line) { 'zsh -lic gem\ install' }
    let(:message) { "gem install failed, exit 1\na\n" }

    before do
      stub(shell).capture2e(*ssh, line) { answer(out) }
      mock(terminal).abort(message) { raise SystemExit }
    end

    it('aborts') do
      expect { sut.there(step, 'gem install') }.to raise_error(SystemExit)
    end
  end

  describe '#copy' do
    before { mock(shell).capture2e(*scp) { answer('') } }

    it('copies the gem to the host') { sut.copy('duder.gem') }

    context 'when the copy fails' do
      let(:good) { false }
      let(:message) { "scp failed, exit 1\n" }

      before { mock(terminal).abort(message) { raise SystemExit } }

      it('aborts') do
        expect { sut.copy('duder.gem') }.to raise_error(SystemExit)
      end
    end
  end

  describe '#answers?' do
    before { stub(shell).capture2e(*ssh, 'zsh -lic true') { answer('') } }

    it('is true when the host answers') { expect(sut.answers?).to be true }

    context 'when the host does not answer' do
      let(:good) { false }

      it('is false') { expect(sut.answers?).to be false }
    end
  end
end
