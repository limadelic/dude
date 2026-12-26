require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/twins'

describe Dude::Dudes::Lists::Twins do
  include RR::DSL

  before do
    @rows = [row('one'), row('two')]
    @jobs = []
    stub(Dude::Loops::Agents).new.stub!.rows('--all') { @rows }
    stub(Dude::Job::Reader).new.stub!.call { @jobs }
    stub(Dude::Helpers.registry).doms { { 'fig' => { 'label' => '/fig' } } }
  end

  def row(id, name = 'finch', cwd = '/fig')
    { 'name' => name, 'sessionId' => id, 'state' => 'idle', 'cwd' => cwd }
  end

  def printed
    text = +''
    twins = described_class.new
    stub(twins).puts { |line| text << line }
    twins.run
    JSON.parse(text)
  end

  it 'lists two sessions with one name' do
    twins = printed['twins']
    expect(twins.map { |twin| twin['name'] }).to eq ['finch']
    expect(twins[0]['sessions'].map { |it| it['sessionId'] })
      .to eq %w[one two]
  end

  it 'gives each twin the color of its job' do
    @jobs = [{ sessionId: 'two', color: 'red' }]
    colors = printed['twins'][0]['sessions'].map { |it| it['color'] }
    expect(colors).to eq [nil, 'red']
  end

  it 'has no twins for one session in two rows' do
    @rows = [row('one'), row('one')]
    expect(printed).to eq('twins' => [], 'strays' => [])
  end

  it 'has no twins for a fork and its dude' do
    @rows = [row('one'), row('two', 'finch ⑂ tern')]
    expect(printed['twins']).to eq []
  end

  it 'lists a session out of each dom as a stray' do
    @rows = [row('one', 'finch', '/away')]
    expect(printed['strays']).to eq [
      {
        'name' => 'finch', 'sessionId' => 'one',
        'state' => 'idle', 'cwd' => '/away'
      }
    ]
  end

  it 'takes the folder of the job before the folder of the row' do
    @rows = [row('one', 'finch', '/away'), row('two', 'wren')]
    @jobs = [
      { sessionId: 'one', cwd: '/fig' }, { sessionId: 'two', cwd: '/gone' }
    ]
    expect(printed['strays'].map { |it| it['cwd'] }).to eq ['/gone']
  end

  it 'says when claude is missing' do
    stub(Dude::Loops::Agents).new.stub!.rows('--all') do
      raise Dude::Dudes::Claude::Missing
    end
    expect { expect { printed }.to raise_error(SystemExit) }
      .to output("failed: claude is not on PATH\n").to_stderr
  end
end
