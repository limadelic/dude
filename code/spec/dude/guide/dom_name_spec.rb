require 'json'
require 'dude/guide/consent'

RSpec.describe Dude::Guide::Consent do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:live) { [] }

  before do
    data = {
      'doms' => { 'fig' => {} },
      'silos' => { 'donny' => { 'id' => 'd', 'home' => home } }
    }
    File.write(roster, JSON.dump(data))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { live }
    allow(Dude::Dudes::Paint).to receive(:job_of).and_return({})
  end

  def tree
    paths = Dir.glob("#{home}/**/*", File::FNM_DOTMATCH)
    paths.map { [_1, File.read(_1)] rescue _1 }
  end

  def fails(line)
    snap = tree
    expect { described_class.new.words("dude #{line}", nil) }
      .to raise_error(Dude::Guide::Failed, "failed: no dude named fig\n")
    expect(tree).to eq snap
  end

  def asks(line)
    expect { described_class.new.words("dude #{line}", nil) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 428 }
  end

  it 'fails for dude fig color blue and writes nothing' do
    fails('fig color blue')
  end

  it 'fails for dude color fig blue and writes nothing' do
    fails('color fig blue')
  end

  it 'fails for dude fig on and writes nothing' do
    fails('fig on')
  end

  it 'fails for dude on fig and writes nothing' do
    fails('on fig')
  end

  it 'fails for dude fig off and writes nothing' do
    fails('fig off')
  end

  it 'fails for dude off fig and writes nothing' do
    fails('off fig')
  end

  it 'asks the question for dude donny color blue' do
    asks('donny color blue')
  end

  it 'fails for dude fig rm and writes nothing' do
    fails('fig rm')
  end

  it 'fails for dude rm fig and writes nothing' do
    fails('rm fig')
  end

  it 'asks the question for dude donny rm' do
    asks('donny rm')
  end

  context 'when donny is live' do
    let(:live) do
      [{ 'id' => 'l', 'name' => 'donny', 'sessionId' => 'd', 'pid' => 1 }]
    end

    it 'asks the question for dude donny off' do
      asks('donny off')
    end
  end

  it 'asks the question for dude donny on when donny is off' do
    asks('donny on')
  end
end
