require 'tmpdir'
require 'fileutils'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/job/find'

describe Dude::Job::Find do
  include RR::DSL

  let(:sut) { described_class.new(key, value) }
  let(:files) do
    {
      'nag' => { 'name' => 'nag', 'sessionId' => 'sid-1' },
      'kent' => { 'name' => 'kent', 'sessionId' => 'sid-2' }
    }
  end

  around { |ex| Dir.mktmpdir { |dir| @home = dir; ex.run } }
  let(:home) { @home }

  before do
    stub(Dir).home { home }
    files.each { |name, state| write(name, JSON.generate(state)) }
  end

  def write(name, text)
    FileUtils.mkdir_p("#{home}/.claude/jobs/#{name}")
    File.write("#{home}/.claude/jobs/#{name}/state.json", text)
  end

  def path(name)
    "#{home}/.claude/jobs/#{name}/state.json"
  end

  context 'by session id' do
    let(:key) { 'sessionId' }
    let(:value) { 'sid-2' }

    it 'finds the state.json holding that session id' do
      expect(sut.call).to eq(path('kent'))
    end
  end

  context 'by name' do
    let(:key) { 'name' }
    let(:value) { 'nag' }

    it 'finds the state.json holding that name' do
      expect(sut.call).to eq(path('nag'))
    end
  end

  context 'when a broken job sorts first' do
    let(:key) { 'sessionId' }
    let(:value) { 'sid-2' }

    before { write('a-broken', '{ broken') }

    it 'passes it over and finds the job of the session' do
      expect(sut.call).to eq(path('kent'))
    end
  end

  context 'when two jobs hold the session' do
    let(:key) { 'sessionId' }
    let(:value) { 'sid-2' }
    let(:files) do
      {
        'kent' => { 'sessionId' => 'sid-2' },
        'nag' => { 'sessionId' => 'sid-2' }
      }
    end

    it('takes the first') { expect(sut.call).to eq(path('kent')) }
  end

  context 'when no job has the value' do
    let(:key) { 'name' }
    let(:value) { 'nobody' }

    it 'is nil' do
      expect(sut.call).to be_nil
    end
  end

  context 'when the value is nil and a job has no such key' do
    let(:key) { 'sessionId' }
    let(:value) { nil }

    before { write('a-no-session', JSON.generate('name' => 'nag')) }

    it 'is nil' do
      expect(sut.call).to be_nil
    end
  end
end
