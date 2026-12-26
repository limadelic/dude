require 'json'
require 'tmpdir'
require 'dude/guide/new_dude'

RSpec.describe Dude::Guide::NewDude do
  include_context 'made-up home'

  let(:rug) { File.join(ENV.fetch('HOME'), 'rug') }
  let(:live) { [] }
  let(:data) { { 'doms' => {}, 'silos' => { 'donny' => { 'id' => 'd' } } } }
  let(:roster) { File.join(ENV.fetch('HOME'), 'roster.json') }

  before do
    File.write(roster, JSON.dump(data))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { live }
    allow(Dir).to receive(:pwd).and_return(rug)
  end

  def question(line) = described_class.new(line.split(' ', -1)).question

  def text(name, folder = 'rug')
    "This makes #{name} in #{folder}, and starts him. y/n"
  end

  def refusal(line)
    question(line)
  rescue Dude::Guide::Reject => e
    [e.status, e.message]
  end

  {
    'new' => 'dude', 'new color red' => 'dude', 'new walter' => 'walter',
    'new @walter' => 'walter', 'new walter color red' => 'walter',
    'new kent.walter' => 'kent.walter', 'new 42' => '42',
    'new @color red' => 'dude'
  }.each do |line, name|
    it "asks for #{line.inspect}" do
      expect(question(line)).to eq text(name)
    end
  end

  [
    '', 'new ', 'new on', 'new eli', 'new @eli', 'new color',
    'new color gren', 'new walter color',
    'new walter color gren', 'new walter please', 'new walter donny',
    'new solo walter', 'new solo walter dom fig', 'new walter dom fig',
    'new fork kit', 'new fork', 'new core', 'new dom fig x', 'new -x',
    'new walter ⑂ kit', 'new ..', 'new ../walter', "new wal\nter", 'new @',
    'ne walter', 'on walter', 'off walter', 'mv walter donny', 'rm walter'
  ].each do |line|
    it "refuses #{line.inspect}" do
      book = %w[new on off mv rm].include?(line.split.first)
      text = book ? Dude::Guide::Typed::BOOK : Dude::Guide::Typed::REFUSED
      expect(refusal(line)).to eq [422, text]
    end
  end

  it 'fails for a name that is there' do
    expect { question('new donny') }.to raise_error(
      Dude::Guide::Failed, "failed: donny is there already\n"
    )
  end

  it 'writes nothing before the y' do
    home = ENV.fetch('HOME')
    before = Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).sort
    question('new walter')
    expect(Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).sort)
      .to eq before
  end

  context 'when the default names are taken' do
    let(:live) { [{ 'name' => 'dude' }, { 'name' => 'dude1' }] }

    it 'asks with the next free name' do
      expect(question('new')).to eq text('dude2')
    end
  end

  it 'asks with the folder of the dom of the home' do
    allow(Dir).to receive(:pwd).and_return("#{rug}/.claude/dudes/donny")
    expect(question('new walter')).to eq text('walter')
  end

  context 'when the caller is in a dom' do
    let(:doms) { { 'fig' => { 'path' => "#{rug}/lane" } } }
    let(:data) do
      { 'doms' => doms, 'silos' => { 'donny' => { 'dom' => 'fig' } } }
    end

    before do
      allow_any_instance_of(Dude::Local::Session)
        .to receive(:name).and_return('donny')
    end

    it 'asks with the folder of the dom' do
      expect(question('new walter')).to eq text('walter', 'lane')
    end

    context 'when the dom is unknown' do
      let(:doms) { {} }

      it 'refuses with 422 and prints nothing' do
        expect { @answer = refusal('new walter') }.not_to output.to_stderr
        expect(@answer).to eq [422, "failed: unknown dom: fig\n"]
      end
    end
  end

  it 'refuses when claude is not there' do
    allow_any_instance_of(Dude::Loops::Agents)
      .to receive(:rows).and_raise(Dude::Dudes::Claude::Missing)
    expect(refusal('new')).to eq [422, "claude is not on PATH\n"]
  end
end
