require 'json'
require 'dude/guide/off_dude'

RSpec.describe Dude::Guide::OffDude do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:data) do
    silos = { 'walter' => { 'id' => 'w' }, 'dude' => { 'id' => 'd' } }
    { 'doms' => {}, 'silos' => silos }
  end
  let(:live) { true }

  before do
    File.write(roster, JSON.dump(data))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { live }
  end

  def question(line) = described_class.new(line.split(' ', -1)).question

  def text(name)
    "This stops #{name}. To start it again, type dude #{name} on. y/n"
  end

  def refusal(line)
    question(line)
  rescue Dude::Guide::Reject => e
    [e.status, e.message]
  end

  def refusal_text(line)
    question(line)
  rescue Dude::Guide::Failed => e
    e.message.chomp
  end

  def command_refusal(words)
    registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
    Dude::Helpers::Cli.checked(words, registry)
  rescue Dude::Refusal => e
    e.message
  end

  def snapshot
    Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).sort.map do |path|
      [path, File.file?(path) ? File.read(path) : nil]
    end
  end

  it 'asks for off NAME' do
    expect(question('off walter')).to eq text('walter')
  end

  it 'asks for NAME off' do
    expect(question('walter off')).to eq text('walter')
  end

  it 'asks for the dude dude when bare off, and types back no name' do
    expect(question('off')).to eq(
      'This stops dude. To start it again, type dude on. y/n'
    )
  end

  it 'types back the name when the reader typed dude' do
    expect(question('off dude')).to eq text('dude')
  end

  context 'when the dude is off already' do
    let(:live) { false }

    it 'fails with the gem line and asks nothing' do
      expect { question('off walter') }.to raise_error(
        Dude::Guide::Failed, "walter is off already\n"
      )
    end
  end

  context 'when the dude is only in off.json' do
    let(:data) { { 'doms' => {}, 'silos' => { 'dude' => { 'id' => 'd' } } } }

    before do
      parked = { 'walter' => { 'id' => 'w' } }
      File.write(File.join(home, 'off.json'), JSON.dump(parked))
      allow(Dude::Dudes::Parked).to receive(:new).and_return(
        Dude::Dudes::Parked.new(File.join(home, 'off.json'))
      )
    end

    let(:live) { false }

    it 'says it is off already and asks nothing' do
      expect { question('off walter') }.to raise_error(
        Dude::Guide::Failed, "walter is off already\n"
      )
    end
  end

  it 'fails with the gem line for no such dude' do
    expect { question('off ghost') }.to raise_error(
      Dude::Guide::Failed, "failed: no dude named ghost\n"
    )
  end

  it 'fails with the busy line of the shell when the sessions fail' do
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?)
      .and_raise(Dude::Dudes::Claude::Busy, 'busy')
    expect { question('off walter') }.to raise_error(
      Dude::Guide::Failed, "failed: walter: busy\n"
    )
  end

  it 'prints the busy line of the command after the y' do
    allow_any_instance_of(Dude::Dudes::Park).to receive(:call)
      .and_raise(Dude::Dudes::Claude::Busy, 'busy')
    registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
    switch = Dude::Helpers::SwitchCommand.new(%w[@ walter off], registry)
    expect { switch.off }.to output("failed: walter: busy\n").to_stdout
      .and raise_error(SystemExit)
  end

  ['off walter donny', 'off dom fig', 'off doms', 'off *', 'off walter off']
    .each do |line|
    it "refuses #{line.inspect} with 422" do
      expect(refusal(line).first).to eq 422
    end
  end

  context 'against the command' do
    let(:registry) { Dude::Transcript::DudeRegistry.new.tap(&:load) }

    it 'says the same line as the command for off already' do
      allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { false }
      page = refusal_text('off walter')
      expect { Dude::Helpers::SwitchCommand.new(%w[@ walter off], registry).off }
        .to output("#{page}\n").to_stdout
    end

    it 'says the same line as the command for no such dude' do
      expect(refusal_text('off ghost')).to eq(
        command_refusal(%w[off ghost])
      )
    end

    it 'says the same line as the command for NAME off' do
      expect(refusal_text('ghost off')).to eq(
        command_refusal(%w[ghost off])
      )
    end
  end

  it 'writes nothing for the question' do
    before = snapshot
    question('off walter')
    expect(snapshot).to eq before
  end
end
