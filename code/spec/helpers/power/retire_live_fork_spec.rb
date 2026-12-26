require_relative '../../spec_helper'
require 'json'
require_relative '../../../lib/dude/helpers/power/retire_command'

describe Dude::Helpers::Power::RetireCommand do
  include RR::DSL

  let(:sut) { described_class.new(%w[walter rm], registry) }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:writer) { Object.new }
  let(:roster) do
    {
      'walter' => { 'id' => 'w1', 'dom' => 'plum' },
      'walter ⑂ feat' => {
        'id' => 'f1', 'parent' => 'walter', 'fork' => 'feat'
      }
    }
  end
  let(:rows) do
    [
      {
        'name' => 'walter', 'id' => 'w1', 'sessionId' => 's1', 'pid' => 1,
        'state' => 'running', 'cwd' => '/fixture/plum/walter'
      },
      {
        'name' => 'walter ⑂ feat', 'id' => 'f1', 'sessionId' => 's2',
        'pid' => 2, 'state' => 'running', 'cwd' => '/fixture/plum/feat'
      }
    ]
  end
  let(:claude) { [] }
  let(:seat) { Object.new }
  let(:ok) { Struct.new(:success?).new(true) }

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { nil }
    stub(Dude::Helpers::Selection).new(anything, registry) { selection }
    stub(selection).all_names { ['walter'] }
    stub(registry).roster { roster }
    stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(registry).doms { { 'plum' => { 'path' => '/fixture/plum' } } }
    stub(registry).removed_rows { {} }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).remove
    stub(Dude::Dudes::Sleep::Seat).new { seat }
    stub(seat).call
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--all', '--json') do
      [JSON.generate(rows), '', ok]
    end
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
      [JSON.generate(rows), '', ok]
    end
    stub(Dude::Launch::Child).capture3 do |*args, **|
      claude << args.drop_while { |arg| arg.is_a?(Hash) }
      ['', '', ok]
    end
  end

  it 'stops and removes only walter, never its fork' do
    expect { sut.remove }.to output("removed: walter\n").to_stdout
    expect(claude.map { |args| args[1] }.uniq).to eq(%w[stop rm])
    expect(claude.select { |args| args.include?('f1') }).to be_empty
    expect(claude.select { |args| args.include?('s2') }).to be_empty
  end

  it 'marks only walter removed' do
    stub(writer).remove('silos', 'walter', 'w1')
    dont_allow(writer).remove('silos', 'walter ⑂ feat', anything)
    expect { sut.remove }.to output("removed: walter\n").to_stdout
  end
end
