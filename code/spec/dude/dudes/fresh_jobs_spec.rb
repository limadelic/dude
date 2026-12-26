require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fresh_jobs'

describe Dude::Dudes::FreshJobs do
  include RR::DSL

  let(:sut) { described_class.new('robin', ['job0']) }
  let(:agents) { Object.new }
  let(:rows) do
    [
      { 'id' => 'job0', 'name' => 'robin' },
      { 'id' => 'job1', 'name' => 'robin' }
    ]
  end

  before do
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { rows }
    stub(Dude::Dudes::Claude).run
  end

  it 'stops and removes a new job of the name' do
    mock(Dude::Dudes::Claude).run('stop', 'job1')
    mock(Dude::Dudes::Claude).run('rm', 'job1')
    sut.drop
  end

  it 'never stops a job from before' do
    dont_allow(Dude::Dudes::Claude).run('stop', 'job0')
    dont_allow(Dude::Dudes::Claude).run('rm', 'job0')
    sut.drop
  end

  context 'when a new job has another name' do
    let(:rows) { [{ 'id' => 'job2', 'name' => 'walter' }] }

    it 'never stops it' do
      dont_allow(Dude::Dudes::Claude).run('stop', 'job2')
      sut.drop
    end
  end

  context 'when stopping a job fails' do
    let(:rows) do
      [
        { 'id' => 'job1', 'name' => 'robin' },
        { 'id' => 'job2', 'name' => 'robin' }
      ]
    end

    before do
      stub(Dude::Dudes::Claude).run('stop', 'job1') do
        raise Dude::Dudes::Claude::Failed, 'busy'
      end
    end

    it 'goes on to remove and stop the next job' do
      mock(Dude::Dudes::Claude).run('rm', 'job1')
      mock(Dude::Dudes::Claude).run('stop', 'job2')
      mock(Dude::Dudes::Claude).run('rm', 'job2')
      sut.drop
    end
  end
end
