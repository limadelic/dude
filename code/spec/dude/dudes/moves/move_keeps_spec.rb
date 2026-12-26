require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/parked'
require_relative '../../../../lib/dude/dudes/sleep/unpark'
require_relative '../../../../lib/dude/job/state_file'
require 'json'
require 'tmpdir'

describe 'a move and a rename keep what they hold' do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |home|
      @home = home
      example.run
    end
  end

  let(:unset) do
    { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
  end
  let(:status) { Object.new }

  it 'a move keeps the color of the job' do
    path = File.join(@home, 'state.json')
    job = { 'name' => 'otter', 'color' => 'orange' }
    File.write(path, JSON.pretty_generate(job))
    Dude::Job::StateFile.new(path).merge('cwd' => File.join(@home, 'plum'))
    expect(JSON.parse(File.read(path))['color']).to eq('orange')
  end

  it 'a rename resumes the session id under the new name' do
    path = File.join(@home, 'off.json')
    File.write(path, JSON.generate('otter' => { 'id' => 'o1', 'cwd' => @home }))
    Dude::Dudes::Sleep::Parked.new(path).rename({ 'otter' => 'wren' }, {}, {})
    stub(Dude::Dudes::Birth::TranscriptFile).new('o1') { transcript }
    stub(status).success? { true }
    mock(Dude::Launch::Child).capture3(
      unset, 'claude', '--bg', '--name', 'wren', '--resume', 'o1', chdir: @home
    ) { ["backgrounded · 1a2b3c4d · wren\n", '', status] }
    registry = Object.new.tap { |roster| stub(roster).known_rows { {} } }
    parked = Dude::Dudes::Sleep::Parked.new(path)
    Dude::Dudes::Sleep::Unpark.new('wren', parked, nil, registry).call
  end

  def transcript
    file = Object.new
    stub(file).exist? { true }
    file
  end
end
