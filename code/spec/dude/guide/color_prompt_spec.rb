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
    allow(Dude::Dudes::Paint).to receive(:job_of).and_return({})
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

  it 'asks the question for color walter blue and runs nothing' do
    expect(asked('dude walter color blue')['question'])
      .to eq 'This changes the color of walter to blue. y/n'
    expect(ran).to be_empty
  end

  it 'runs color walter blue after the y' do
    code = asked('dude walter color blue')['code']
    call('dude walter color blue', code)
    expect(ran).to eq [%w[walter color blue]]
  end

  it 'refuses a yes with 410 when the dude goes away and runs nothing' do
    code = asked('dude walter color blue')['code']
    File.write(roster, JSON.dump({ 'doms' => {}, 'silos' => {} }))
    expect { call('dude walter color blue', code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect(ran).to be_empty
  end

  it 'refuses a yes for another color with 410' do
    code = asked('dude walter color blue')['code']
    expect { call('dude walter color red', code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect(ran).to be_empty
  end
end
