require 'fileutils'
require 'json'
require 'dude/guide/consent'

RSpec.describe Dude::Guide::Consent do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:silos) { { 'walter' => { 'id' => 'w', 'removed' => true } } }
  let(:doms) { {} }
  let(:live) { [] }
  let(:consent) { described_class.new }
  let(:unknown) do
    '. dude does not know its permission mode and passes none: ' \
      'Claude starts with its own settings. y/n'
  end

  before do
    set_roster(silos, doms)
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { live }
    allow(Dude::Dudes::ResumeFlags).to receive(:flags).and_return([])
    allow(Dude::Dudes::ResumeFlags).to receive(:default_mode)
      .and_return(:unknown)
  end

  def set_roster(silos, doms = {})
    File.write(roster, JSON.dump('doms' => doms, 'silos' => silos))
  end

  def ask(line)
    consent.words("dude #{line}", nil)
  rescue Dude::Guide::Reject => e
    e
  end

  def code_of(error) = JSON.parse(error.message)['code']

  def question_of(error) = JSON.parse(error.message)['question']

  def brings(name, tail) = "This brings #{name} back and starts it#{tail}"

  def tree
    Dir.glob("#{home}/**/*", File::FNM_DOTMATCH).sort.map do |path|
      File.file?(path) ? [path, File.read(path)] : path
    end
  end

  def mode_folder
    folder = File.join(home, 'made')
    FileUtils.mkdir_p("#{folder}/.claude")
    folder
  end

  def write_mode(folder, mode)
    settings = { 'permissions' => { 'defaultMode' => mode } }
    File.write("#{folder}/.claude/settings.json", JSON.dump(settings))
  end

  it 'asks for a removed walter and writes nothing' do
    before = tree
    error = ask('walter -rm')
    expect(error.status).to eq 428
    expect(question_of(error)).to eq brings('walter', unknown)
    expect(tree).to eq before
  end

  it 'runs the typed argv once after the yes' do
    code = code_of(ask('walter -rm'))
    expect(consent.words('dude walter -rm', code)).to eq %w[walter -rm]
    expect { consent.words('dude walter -rm', code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  end

  it 'refuses a yes when walter is not removed any more with 410' do
    code = code_of(ask('walter -rm'))
    set_roster('walter' => { 'id' => 'w' })
    expect { consent.words('dude walter -rm', code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  end

  it 'refuses a yes when the mode of the dom folder changes with 410' do
    folder = mode_folder
    doms = { 'made' => { 'path' => folder } }
    row = { 'id' => 'w', 'removed' => true, 'dom' => 'made' }
    set_roster({ 'walter' => row }, doms)
    code = code_of(ask('walter -rm'))
    write_mode(folder, 'acceptEdits')
    expect { consent.words('dude walter -rm', code) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  end

  context 'when a live walter holds the name' do
    let(:live) do
      [{ 'name' => 'walter', 'sessionId' => 'x', 'state' => 'idle' }]
    end

    it 'asks with walter1 as the new name' do
      expect(question_of(ask('walter -rm')))
        .to eq "This brings walter back as walter1 and starts it#{unknown}"
    end
  end

  context 'when walter1 was set aside from walter' do
    let(:silos) do
      {
        'walter' => { 'id' => 'x' },
        'walter1' => { 'id' => 'w', 'removed' => true, 'was' => 'walter' }
      }
    end
    let(:live) do
      [{ 'name' => 'walter', 'sessionId' => 'x', 'state' => 'idle' }]
    end

    it 'says no dude named walter for the removed walter1' do
      expect { consent.words('dude walter -rm', nil) }
        .to raise_error(Dude::Guide::Failed, "failed: no dude named walter\n")
    end
  end

  it 'fails for a dom fig with no dude fig and writes nothing' do
    doms = { 'fig' => {} }
    set_roster({}, doms)
    before = tree
    expect { consent.words('dude fig -rm', nil) }
      .to raise_error(Dude::Guide::Failed, "failed: no dude named fig\n")
    expect(tree).to eq before
  end

  it 'asks for a removed dude fig with the same dom fig in the roster' do
    row = { 'id' => 'f', 'removed' => true }
    set_roster({ 'fig' => row }, { 'fig' => {} })
    expect(question_of(ask('fig -rm'))).to eq brings('fig', unknown)
  end

  it 'fails for a name that is not removed' do
    expect { consent.words('dude ghost -rm', nil) }
      .to raise_error(Dude::Guide::Failed, "failed: no dude named ghost\n")
  end

  it 'asks for bare -rm as the default dude' do
    set_roster('dude' => { 'id' => 'd', 'removed' => true })
    expect(question_of(ask('-rm'))).to eq brings('dude', unknown)
  end

  it 'refuses a set with 422' do
    expect(ask('walter kate -rm').status).to eq 422
  end

  it 'refuses a fork with 422' do
    expect(ask('walter ⑂ fig -rm').status).to eq 422
  end

  it 'asks for a removed dude with a dom key' do
    folder = mode_folder
    write_mode(folder, 'acceptEdits')
    set_roster(
      { 'walter' => { 'id' => 'w', 'removed' => true, 'dom' => 'made' } },
      { 'made' => { 'path' => folder } }
    )
    expect(question_of(ask('walter -rm'))).to eq(
      'This brings walter back and starts it in the permission mode ' \
      'acceptEdits. y/n'
    )
  end
end
