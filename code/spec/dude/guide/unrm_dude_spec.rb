require 'fileutils'
require 'json'
require 'dude/guide/consent'
require 'dude/guide/unrm_dude'

RSpec.describe Dude::Guide::UnrmDude do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:data) do
    silos = { 'walter' => { 'id' => 'w', 'removed' => true } }
    { 'doms' => {}, 'silos' => silos }
  end
  let(:unknown) do
    '. dude does not know its permission mode and passes none: ' \
      'Claude starts with its own settings. y/n'
  end

  before do
    File.write(roster, JSON.dump(data))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow(Dude::Dudes::ResumeFlags).to receive(:default_mode)
      .and_return(:unknown)
  end

  def question(line) = described_class.new(line.split(' ', -1)).question

  def brings(name, tail) = "This brings #{name} back and starts it#{tail}"

  def flags(list)
    allow(Dude::Dudes::ResumeFlags).to receive(:flags).and_return(list)
  end

  it 'asks for walter -rm of a removed dude' do
    expect(question('walter -rm')).to eq brings('walter', unknown)
  end

  it 'asks for -rm walter of a removed dude' do
    expect(question('-rm walter')).to eq brings('walter', unknown)
  end

  it 'asks for bare -rm as the default dude' do
    data['silos']['dude'] = { 'id' => 'd', 'removed' => true }
    File.write(roster, JSON.dump(data))
    expect(question('-rm')).to eq brings('dude', unknown)
  end

  it 'asks the prompts text for a default mode' do
    flags(['--permission-mode', 'default'])
    expect(question('walter -rm'))
      .to eq brings('walter', Dude::Guide::StartTail::PROMPTS)
  end

  it 'asks the free text for the bypass flag' do
    flags([Dude::Dudes::Start::SKIP])
    expect(question('walter -rm'))
      .to eq brings('walter', Dude::Guide::StartTail::FREE)
  end

  it 'asks the mode text for a named mode' do
    flags(['--permission-mode', 'acceptEdits'])
    expect(question('walter -rm'))
      .to eq brings('walter', ' in the permission mode acceptEdits. y/n')
  end

  it 'fails with the shell line for a name that is not removed' do
    expect { question('ghost -rm') }
      .to raise_error(Dude::Guide::Failed, "failed: no dude named ghost\n")
  end

  it 'asks with the new name when the name is held' do
    data['silos']['walter'] = { 'id' => 'w', 'removed' => true }
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) do
      [{ 'name' => 'walter', 'sessionId' => 'x', 'state' => 'idle' }]
    end
    allow(Dude::Dudes::Aside).to receive(:plan)
      .and_return([['walter', 'walter1']])
    expect(question('walter -rm'))
      .to eq "This brings walter back as walter1 and starts it#{unknown}"
  end

  it 'refuses a dom with 422' do
    expect { question('dom fig -rm') }
      .to raise_error(Dude::Guide::Reject) { |e| expect(e.status).to eq 422 }
  end

  def folder_mode(mode)
    folder = File.join(home, 'folder')
    FileUtils.mkdir_p("#{folder}/.claude")
    data = { 'permissions' => { 'defaultMode' => mode } }
    File.write("#{folder}/.claude/settings.json", JSON.dump(data))
    allow(Dude::Dudes::StartFolder).to receive(:of).and_return(folder)
  end

  it 'asks the mode of the settings of the dude folder' do
    folder_mode('acceptEdits')
    flags([])
    expect(question('walter -rm')).to eq(
      'This brings walter back and starts it in the permission mode ' \
      'acceptEdits. y/n'
    )
  end

  it 'asks the saved and the settings mode when a respawn differs' do
    folder_mode('default')
    row = { 'sessionId' => 'x', 'cwd' => File.join(home, 'folder') }
    allow_any_instance_of(Dude::Dudes::Route)
      .to receive(:stopped).and_return(row)
    allow(Dude::Dudes::ResumeFlags).to receive(:job_flags)
      .and_return(['--permission-mode', 'acceptEdits'])
    expect(question('walter -rm')).to eq(
      'This brings walter back and starts it. dude passes no permission ' \
      'mode: Claude can use the saved one (acceptEdits) or the one in ' \
      'its settings (prompts on). y/n'
    )
  end

  it 'maps -rm to this class in Consent' do
    expect(Dude::Guide::Consent::VERBS['-rm']).to eq described_class
  end
end
