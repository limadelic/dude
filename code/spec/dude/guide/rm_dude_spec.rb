require 'json'
require 'dude/guide/rm_dude'

RSpec.describe Dude::Guide::RmDude do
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

  def on_text(name, back = "dude #{name}")
    "This stops #{name} and strikes it through in dude ls. " \
      "To get it back, type #{back} -rm. y/n"
  end

  def off_text(name, back = "dude #{name}")
    "This strikes #{name} through in dude ls. " \
      "To get it back, type #{back} -rm. y/n"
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

  it 'asks for rm NAME of a live dude' do
    expect(question('rm walter')).to eq on_text('walter')
  end

  it 'asks for NAME rm of a live dude' do
    expect(question('walter rm')).to eq on_text('walter')
  end

  it 'asks the off text for a dude that is off' do
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { false }
    expect(question('walter rm')).to eq off_text('walter')
  end

  it 'asks for bare rm as the default dude' do
    expect(question('rm')).to eq on_text('dude', 'dude')
  end

  it 'asks the off text for bare rm of a dude that is off' do
    allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { false }
    expect(question('rm')).to eq off_text('dude', 'dude')
  end

  it 'fails with the line of the command for no such dude' do
    expect(refusal_text('rm ghost')).to eq command_refusal(%w[rm ghost])
  end

  it 'fails with the line of the command for NAME rm of no such dude' do
    expect(refusal_text('ghost rm')).to eq command_refusal(%w[ghost rm])
  end

  it 'fails with the line for a removed dude' do
    data['silos']['walter'] = { 'id' => 'w', 'removed' => true }
    File.write(roster, JSON.dump(data))
    expect(refusal_text('rm walter'))
      .to eq 'failed: no dude named walter'
  end

  it 'fails with the shell line for two live dudes of one name' do
    row = { 'name' => 'walter', 'id' => 'w', 'state' => 'idle', 'cwd' => '/x' }
    rows = %w[a b].map.with_index do |session, i|
      row.merge('sessionId' => session, 'pid' => i + 1)
    end
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { rows }
    expect(refusal_text('rm walter'))
      .to eq 'failed: more than one dude named walter'
  end

  [
    'rm walter donny', 'rm dom fig', 'rm doms', 'rm *', 'rm walter rm',
    'dom fig rm', 'rm walter -rm', 'rm walter ⑂ tern', 'rm walter donny rm'
  ].each do |line|
    it "refuses #{line.inspect} with 422" do
      expect(refusal(line).first).to eq 422
    end
  end

  it 'writes nothing for the question' do
    before = snapshot
    question('rm walter')
    expect(snapshot).to eq before
  end
end
