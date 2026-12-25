require 'tmpdir'
require 'fileutils'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/job/reader'

describe Dude::Job::Reader do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:jobs) { sut.call }
  let(:files) { { 'nag' => JSON.generate(state) } }
  let(:state) do
    {
      'name' => 'nag', 'cwd' => '/fixture/nag', 'color' => 'red',
      'createdAt' => '2026-12-01', 'sessionId' => 'sid-1',
      'resumeSessionId' => 'sid-0'
    }
  end

  around { |ex| Dir.mktmpdir { |dir| @home = dir; ex.run } }
  let(:home) { @home }

  before do
    stub(Dir).home { home }
    files.each { |name, text| write(name, text) }
  end

  def write(name, text)
    FileUtils.mkdir_p("#{home}/.claude/jobs/#{name}")
    File.write("#{home}/.claude/jobs/#{name}/state.json", text)
  end

  it 'maps a state.json to a job row' do
    expect(jobs.first).to include(
      name: 'nag', cwd: '/fixture/nag', color: 'red',
      createdAt: '2026-12-01', sessionId: 'sid-1', resumeSessionId: 'sid-0'
    )
  end

  it 'loads one job per state.json' do
    expect(jobs.map { |job| job[:name] }).to eq(['nag'])
  end

  context 'with more than one job' do
    let(:files) do
      {
        'a' => job('gone', 'stopped', '2026-12-09'),
        'b' => job('old', 'done', '2026-12-01'),
        'c' => job('new', 'working', '2026-12-02')
      }
    end

    def job(name, state, created)
      JSON.generate('name' => name, 'state' => state, 'createdAt' => created)
    end

    it 'gives the newest first and the stopped last' do
      expect(jobs.map { |job| job[:name] }).to eq(%w[new old gone])
    end
  end

  context 'with a state.json that does not parse' do
    let(:files) do
      { 'nag' => JSON.generate(state), 'broken' => '{ not json' }
    end

    it 'skips the bad file and keeps the other jobs' do
      expect(jobs.map { |job| job[:name] }).to eq(['nag'])
    end
  end
end
