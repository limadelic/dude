require 'json'
require 'tmpdir'
require 'dude/guide/consent'

RSpec.describe Dude::Guide::Consent do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:consent) { described_class.new }

  before do
    File.write(roster, JSON.dump('doms' => {}, 'silos' => { 'donny' => {} }))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow(Dir).to receive(:pwd).and_return(File.join(home, 'rug'))
  end

  def tree = Dir.glob("#{home}/**/*").map { [_1, File.read(_1)] rescue _1 }

  def asked(line)
    consent.words(line, nil)
  rescue Dude::Guide::Reject => e
    JSON.parse(e.message).fetch('code')
  end

  def refused(line, code = nil)
    expect { consent.words(line, code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  end

  it 'runs a read at once, with no question' do
    expect(consent.words('dude local riley', nil)).to eq %w[local riley]
  end

  it 'gives the question of dude new and runs nothing' do
    before = tree
    expect { consent.words('dude new walter', nil) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 428 }
    expect(tree).to eq before
  end

  it 'lets y run that one line' do
    code = asked('dude new walter')
    expect(consent.words('dude new walter', code)).to eq %w[new walter]
  end

  it 'refuses a second y to the same question' do
    code = asked('dude new walter')
    consent.words('dude new walter', code)
    refused('dude new walter', code)
  end

  it 'refuses an old question' do
    old = asked('dude new walter')
    asked('dude new sage')
    refused('dude new walter', old)
  end

  it 'refuses the code on a line that differs from the asked one' do
    code = asked('dude new walter')
    refused('dude new sage', code)
  end

  it 'refuses a yes when the name was taken meanwhile' do
    code = asked('dude new walter')
    silos = { 'donny' => {}, 'walter' => {} }
    File.write(roster, JSON.dump('doms' => {}, 'silos' => silos))
    refused('dude new walter', code)
  end

  it 'refuses an unknown code' do
    asked('dude new walter')
    refused('dude new walter', 'unknown')
  end

  it 'runs nothing when the question gets no y' do
    before = tree
    asked('dude new walter')
    expect(tree).to eq before
  end

  it 'refuses a change that has no question' do
    %w[rm\ walter mv\ sage global\ some\ new\ text].each do |line|
      expect { consent.words("dude #{line}", nil) }
        .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 422 }
    end
  end

  context 'when walter is running' do
    let(:live) { true }

    before do
      silos = { 'donny' => {}, 'walter' => { 'id' => 'w' } }
      File.write(roster, JSON.dump('doms' => {}, 'silos' => silos))
      allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { live }
    end

    it 'gives the question of dude off and runs nothing' do
      before = tree
      expect(asked('dude off walter')).to be_a(String)
      expect(tree).to eq before
    end

    it 'lets y run off walter once' do
      code = asked('dude off walter')
      expect(consent.words('dude off walter', code)).to eq %w[off walter]
    end

    it 'refuses a yes when walter is off meanwhile' do
      code = asked('dude off walter')
      allow_any_instance_of(Dude::Dudes::Park).to receive(:live?) { false }
      refused('dude off walter', code)
    end
  end

  context 'when the line is on walter' do
    before do
      silos = { 'donny' => {}, 'walter' => { 'id' => 'w', 'home' => home } }
      File.write(roster, JSON.dump('doms' => {}, 'silos' => silos))
    end

    it 'asks the question of on walter' do
      expect { consent.words('dude on walter', nil) }
        .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 428 }
    end

    it 'refuses a yes when the text changed before it' do
      code = asked('dude on walter')
      File.write(
        File.join(home, '.claude', 'settings.json'),
        JSON.dump('permissions' => { 'defaultMode' => 'bypassPermissions' })
      )
      refused('dude on walter', code)
    end
  end

  it 'refuses a message' do
    expect { consent.words('dude walter hello there', nil) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 422 }
  end

  it 'refuses a line with a shell sign' do
    expect { consent.words('dude ls; rm walter', nil) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 422 }
  end
end
