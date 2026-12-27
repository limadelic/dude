require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/runner'
require_relative '../../examples/fresh_usage_cache'

describe Dude::StatusLine::Runner do
  include RR::DSL
  include_context 'fresh usage cache'
  include_context 'made-up home'

  let(:input) do
    {
      'context_window' => { 'used_percentage' => 40 }, 'rate_limits' => {}
    }.to_json
  end
  let(:bar_path) { File.join(Dir.home, '.claude', 'dude', 'bar.json') }

  def write_bar(pieces)
    FileUtils.mkdir_p(File.dirname(bar_path))
    File.write(bar_path, JSON.generate('pieces' => pieces))
  end

  def line
    strip(capture_output { described_class.new(input).run }).strip
  end

  it 'does not compute a piece that is off' do
    write_bar(
      'models' => false, 'usage' => false, 'account' => false, 'pomo' => false
    )
    dont_allow(Dude::StatusLine::Models).new
    expect(line).to start_with('🧠')
  end

  it 'makes no keychain or network call for enterprise with usage off' do
    write_organization_type('claude_enterprise')
    write_bar('usage' => false)
    dont_allow(Dude::Launch::Child).capture3
    dont_allow(Net::HTTP).new
    expect(line).not_to include('ERROR')
  end

  it 'prints an empty line when every piece is off' do
    write_bar(
      'context' => false, 'pomo' => false, 'usage' => false,
      'models' => false, 'account' => false
    )
    expect(line).to eq('')
  end
end
