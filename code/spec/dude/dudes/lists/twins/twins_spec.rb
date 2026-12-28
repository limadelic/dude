require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/lists/twins'

describe Dude::Dudes::Lists::Twins do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:rows) { [] }
  let(:failed) { 'claude is not on PATH' }
  let(:label) { '/fig' }

  before do
    stub(File).realpath { |path| path }
    registry = Object.new
    stub(registry).doms { { 'fig' => { 'label' => label } } }
    stub(Dude::Helpers::Registry).loaded { registry }
    mock(Dude::Loops::Agents).new.mock!.rows('--all') { rows }
    stub(Dude::Job::Reader).new.stub!.call { [] }
  end

  def row(id, name = 'finch', cwd = '/fig')
    { 'name' => name, 'sessionId' => id, 'state' => 'idle', 'cwd' => cwd }
  end

  def session(id)
    {
      'name' => 'finch', 'sessionId' => id, 'state' => 'idle',
      'cwd' => '/fig', 'color' => nil
    }
  end

  def stray(id, cwd)
    { 'name' => 'finch', 'sessionId' => id, 'state' => 'idle', 'cwd' => cwd }
  end

  def twin = { name: 'finch', sessions: [session('one'), session('two')] }

  def json(twins, strays) = JSON.pretty_generate(twins:, strays:) + "\n"

  it 'prints no twins and no strays with no sessions' do
    expect { sut.run }.to output(json([], [])).to_stdout
  end

  context 'with two sessions of one name' do
    let(:rows) { [row('one'), row('two')] }

    it 'prints the twin with both sessions' do
      expect { sut.run }.to output(json([twin], [])).to_stdout
    end
  end

  context 'with one session in two rows' do
    let(:rows) { [row('one'), row('one')] }

    it('is empty') { expect { sut.run }.to output(json([], [])).to_stdout }
  end

  context 'with a session out of each dom' do
    let(:rows) { [row('one', 'finch', '/away')] }

    it 'prints the stray as JSON' do
      expect { sut.run }.to output(json([], [stray('one', '/away')])).to_stdout
    end
  end

  context 'with a dom labelled under the home' do
    let(:label) { '~/dom/fig' }
    let(:rows) { [row('one', 'finch', "#{Spec::Home.dir}/dom/fig")] }

    it 'has no stray for a session in that dom' do
      expect { sut.run }.to output(json([], [])).to_stdout
    end
  end

  context 'with a dom whose label is a link' do
    let(:label) { '/link' }
    let(:rows) { [row('one', 'finch', '/real')] }

    before do
      stub(File).realpath('/link') { '/real' }
      stub(File).realpath('/real') { '/real' }
    end

    it 'has no stray for a session in the real folder' do
      expect { sut.run }.to output(json([], [])).to_stdout
    end
  end

  context 'with a dom whose folder is gone' do
    let(:label) { '/gone' }
    let(:rows) { [row('one', 'finch', '/gone')] }

    before { stub(File).realpath('/gone') { raise Errno::ENOENT } }

    it 'still has no stray for a session in that dom' do
      expect { sut.run }.to output(json([], [])).to_stdout
    end
  end

  context 'without claude' do
    let(:rows) { raise Dude::Dudes::Claude::Missing }

    before { $stderr = StringIO.new }
    after { $stderr = STDERR }

    def quiet_run
      sut.run
    rescue SystemExit
      nil
    end

    it 'exits 1 when claude is missing' do
      expect { sut.run }.to raise_error(having_attributes(status: 1))
    end

    it 'says on stderr when claude is missing' do
      expect { quiet_run }.to output("#{failed}\n").to_stderr
    end
  end
end
