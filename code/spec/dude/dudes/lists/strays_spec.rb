require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/strays'

describe Dude::Dudes::Lists::Strays do
  def row(id, name = 'finch', cwd = '/fig')
    { 'name' => name, 'sessionId' => id, 'state' => 'idle', 'cwd' => cwd }
  end

  def strays(rows, jobs = []) = described_class.new(rows, jobs, ['/fig']).call

  def stray(id, cwd)
    { 'name' => 'finch', 'sessionId' => id, 'state' => 'idle', 'cwd' => cwd }
  end

  it 'lists a session out of each dom as a stray' do
    expect(strays([row('one', 'finch', '/away')])).to eq [stray('one', '/away')]
  end

  it 'has no stray for a session in a dom' do
    expect(strays([row('one')])).to eq []
  end

  context 'with a job in another folder' do
    let(:rows) { [row('one', 'finch', '/away'), row('two', 'wren')] }
    let(:jobs) do
      [{ sessionId: 'one', cwd: '/fig' }, { sessionId: 'two', cwd: '/gone' }]
    end

    it 'takes the folder of the job before the folder of the row' do
      expect(strays(rows, jobs).map { _1['cwd'] }).to eq ['/gone']
    end
  end
end
