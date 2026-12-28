require_relative '../lib/new_names'

describe NewNames do
  let(:fresh) { 'Method new_long_name has 3 words; the limit is 2.' }
  let(:fresh_line) { "lib/a.rb:3 #{fresh}" }
  let(:stale) { 'Method old_long_name has 3 words; the limit is 2.' }
  let(:both) { ['old_long_name', 'new_long_name'] }
  let(:report) do
    {
      'files' => [
        {
          'path' => 'lib/a.rb',
          'offenses' => [
            { 'location' => { 'line' => 3 }, 'message' => fresh },
            { 'location' => { 'line' => 5 }, 'message' => stale }
          ]
        }
      ]
    }
  end

  let(:ok) { Object.new.tap { |status| stub(status).exitstatus { 0 } } }

  def lines(words) = described_class.new(report, words).lines

  it('reports new') { expect(lines(['old_long_name'])).to eq([fresh_line]) }
  it('keeps old') { expect(lines(both)).to eq([]) }
  it('strips _') { expect(lines(['_old_long_name'])).to eq([fresh_line]) }

  describe 'run' do
    let(:shell) { Object.new }

    before do
      stub(Dude).shell { shell }
      mock(shell).capture3('ls') { ['out', '', ok] }
    end

    it('gives the output') { expect(NewNames.run(['ls'], [0])).to eq 'out' }
  end
end
