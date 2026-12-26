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
  let(:on_question) do
    'This stops walter and strikes it through in dude ls. ' \
      'To get it back, type dude walter -rm. y/n'
  end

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

  it 'asks the question for rm walter and runs nothing' do
    error = nil
    begin
      call('dude rm walter')
    rescue Dude::Guide::Reject => e
      error = e
    end
    expect(error.status).to eq 428
    expect(JSON.parse(error.message)['question']).to eq on_question
    expect(ran).to be_empty
  end

  it 'runs rm walter after the y' do
    code = asked('dude rm walter')['code']
    call('dude rm walter', code)
    expect(ran).to eq [%w[rm walter]]
  end

  it 'asks the same question for walter rm' do
    expect(asked('dude walter rm')['question'])
      .to eq asked('dude rm walter')['question']
  end

  it 'runs walter rm once after the y' do
    code = asked('dude walter rm')['code']
    call('dude walter rm', code)
    expect(ran).to eq [%w[walter rm]]
  end

  it 'refuses with the text when claude is missing' do
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?)
      .and_call_original
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows)
      .and_raise(Dude::Dudes::Claude::Missing)
    expect { call('dude rm walter') }.to raise_error(Dude::Guide::Reject) { |e|
      expect(e.status).to eq 422
      expect(e.message).to eq "claude is not on PATH\n"
    }
  end

  it 'refuses a yes when walter is off meanwhile with 410' do
    code = asked('dude rm walter')['code']
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { false }
    expect { call('dude rm walter', code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect(ran).to be_empty
  end

  it 'asks the question for the bare rm, naming dude' do
    expect(asked('dude rm')['question']).to eq(
      'This stops dude and strikes it through in dude ls. ' \
      'To get it back, type dude -rm. y/n'
    )
  end
end
