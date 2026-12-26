require 'json'
require 'dude/guide/prompt'

RSpec.describe Dude::Guide::Prompt do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:data) do
    silos = { 'walter' => { 'id' => 'w' }, 'dude' => { 'id' => 'd' } }
    { 'doms' => {}, 'silos' => silos }
  end
  let(:live) { true }
  let(:prompt) { described_class.new }
  let(:pipe) { IO.pipe }
  let(:out) { +'' }
  let(:reply) do
    Struct.new(:sink) { def stream(_ = {}) = yield(sink) }.new(out)
  end
  let(:ran) { [] }

  before do
    File.write(roster, JSON.dump(data))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { live }
    allow(Dude::Guide::Run).to receive(:new) do |words, _size|
      ran << words
      Dude::Guide::FailedRun.new('ran')
    end
  end

  def call(line, code = nil)
    form = { 'line' => line, 'rows' => '24', 'cols' => '80' }
    form['code'] = code if code
    prompt.call(form, pipe.first, reply)
  end

  def asked(line)
    call(line)
  rescue Dude::Guide::Reject => e
    JSON.parse(e.message)
  end

  def page = out.sub(/\e\]777;exit=\d+\a\z/, '').gsub("\r\n", "\n")

  it 'asks the question for off walter and runs nothing' do
    error = nil
    begin
      call('dude off walter')
    rescue Dude::Guide::Reject => e
      error = e
    end
    expect(error.status).to eq 428
    expect(JSON.parse(error.message)['question'])
      .to eq 'This stops walter. To start it again, type dude walter on. y/n'
    expect(ran).to be_empty
  end

  it 'runs off walter after the y' do
    code = asked('dude off walter')['code']
    call('dude off walter', code)
    expect(ran).to eq [%w[off walter]]
  end

  it 'asks the same question for NAME off' do
    expect(asked('dude walter off')['question'])
      .to eq asked('dude off walter')['question']
  end

  it 'runs NAME off once after the y' do
    code = asked('dude walter off')['code']
    call('dude walter off', code)
    expect(ran).to eq [%w[walter off]]
  end

  it 'refuses with the text when claude is missing' do
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?)
      .and_call_original
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows)
      .and_raise(Dude::Dudes::Claude::Missing)
    expect { call('dude off walter') }.to raise_error(Dude::Guide::Reject) { |e|
      expect(e.status).to eq 422
      expect(e.message).to eq "claude is not on PATH\n"
    }
  end

  context 'when walter is off already' do
    let(:live) { false }

    it 'gives the line of the command, asks nothing, runs nothing' do
      call('dude off walter')
      expect(page).to eq "walter is off already\n"
      expect(ran).to be_empty
    end

    it 'ends the way the command ends: exit 0' do
      call('dude off walter')
      expect(out).to include("\e]777;exit=0\a")
    end
  end

  it 'gives the line for no such dude, asks nothing, runs nothing' do
    call('dude off ghost')
    expect(page).to eq "failed: no dude named ghost\n"
    expect(out).to include("\e]777;exit=1\a")
    expect(ran).to be_empty
  end

  it 'shows the failed line of the lookup, asks nothing, runs nothing' do
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?)
      .and_call_original
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows)
      .and_raise(Dude::Dudes::Claude::Failed, 'boom')
    call('dude off walter')
    expect(page).to eq "failed: walter: boom\n"
    expect(out).to include("\e]777;exit=1\a")
    expect(ran).to be_empty
  end

  it 'refuses a yes when walter is off meanwhile with 410' do
    code = asked('dude off walter')['code']
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { false }
    expect { call('dude off walter', code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect(ran).to be_empty
  end

  it 'asks the question for the bare off' do
    question = asked('dude off')['question']
    expect(question).to eq(
      'This stops dude. To start it again, type dude on. y/n'
    )
  end

  context 'with the bare off when the dude is off' do
    let(:live) { false }

    it 'says the line of the command for the default dude' do
      call('dude off')
      expect { Dude::Helpers::SwitchCommand.new(%w[@ dude off], registry).off }
        .to output(page).to_stdout
    end
  end

  def registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
end
