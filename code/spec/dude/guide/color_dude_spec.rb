require 'json'
require 'dude/guide/color_dude'

RSpec.describe Dude::Guide::ColorDude do
  include_context 'made-up home'

  let(:home) { ENV.fetch('HOME') }
  let(:roster) { File.join(home, 'roster.json') }
  let(:data) do
    silos = { 'walter' => { 'id' => 'w' }, 'dude' => { 'id' => 'd' } }
    { 'doms' => {}, 'silos' => silos }
  end

  before do
    File.write(roster, JSON.dump(data))
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow(Dude::Dudes::Paint).to receive(:job_of).and_return({})
  end

  def question(line) = described_class.new(line.split(' ', -1)).question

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

  it 'asks for color NAME COLOR' do
    expect(question('walter color blue')).to eq(
      'This changes the color of walter to blue. y/n'
    )
  end

  it 'asks the same for color NAME COLOR' do
    expect(question('color walter blue')).to eq(
      'This changes the color of walter to blue. y/n'
    )
  end

  it 'asks the away text for the default color' do
    expect(question('walter color default')).to eq(
      'This takes the color of walter away. y/n'
    )
  end

  it 'refuses a set of dudes with 422' do
    expect(refusal('* color blue').first).to eq 422
  end

  it 'refuses an unknown color with 422' do
    expect(refusal('walter color purple2').first).to eq 422
  end

  it 'asks for the dude dude when bare color' do
    expect(question('color blue')).to eq(
      'This changes the color of dude to blue. y/n'
    )
  end

  it 'asks the away text for bare color default' do
    expect(question('color default')).to eq(
      'This takes the color of dude away. y/n'
    )
  end

  it 'refuses a color word last with 422' do
    expect(refusal('color blue walter').first).to eq 422
  end

  it 'refuses a bare color with an unknown color with 422' do
    expect(refusal('color purple2').first).to eq 422
  end

  it 'fails with no question for a dude with no session' do
    allow(Dude::Dudes::Paint).to receive(:job_of).and_return(nil)
    expect { question('walter color blue') }.to raise_error(
      Dude::Guide::Failed, "failed: no session: walter\n"
    )
  end

  it 'gives 422 when the session lookup is missing' do
    allow(Dude::Dudes::Paint).to receive(:job_of)
      .and_raise(Dude::Dudes::Claude::Missing, 'missing')
    expect(refusal('walter color blue').first).to eq 422
  end

  context 'when there is no row dude' do
    let(:data) { { 'doms' => {}, 'silos' => { 'walter' => { 'id' => 'w' } } } }

    it 'fails with the gem line for no dude dude' do
      expect { question('color blue') }.to raise_error(
        Dude::Guide::Failed, "failed: no dude named dude\n"
      )
    end
  end

  context 'when the dude is removed from the roster' do
    let(:data) { { 'doms' => {}, 'silos' => { 'dude' => { 'id' => 'd' } } } }

    it 'says the line of the command for the removed dude' do
      expect(refusal_text('walter color blue')).to eq(
        command_refusal(%w[walter color blue])
      )
    end
  end

  it 'says the line of the command for no such dude' do
    expect(refusal_text('color ghost blue')).to eq(
      command_refusal(%w[ghost color blue])
    )
  end

  it 'writes nothing for the question' do
    before = snapshot
    question('walter color blue')
    expect(snapshot).to eq before
  end
end
