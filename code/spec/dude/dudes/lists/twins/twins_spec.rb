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

  def json(twins, strays) = JSON.pretty_generate(twins:, strays:)

  def status
    sut.run
  rescue SystemExit
    nil
  end

  context 'with no sessions' do
    before { mock(terminal).puts(json([], [])) }

    it('prints no twins and no strays with no sessions') { sut.run }
  end

  context 'with two sessions of one name' do
    let(:rows) { [row('one'), row('two')] }

    before { mock(terminal).puts(json([twin], [])) }

    it('prints the twin with both sessions') { sut.run }
  end

  context 'with one session in two rows' do
    let(:rows) { [row('one'), row('one')] }

    before { mock(terminal).puts(json([], [])) }

    it('is empty') { sut.run }
  end

  context 'with a session out of each dom' do
    let(:rows) { [row('one', 'finch', '/away')] }

    before { mock(terminal).puts(json([], [stray('one', '/away')])) }

    it('prints the stray as JSON') { sut.run }
  end

  context 'with a dom labelled under the home' do
    let(:label) { '~/dom/fig' }
    let(:rows) { [row('one', 'finch', "#{Spec::Home.dir}/dom/fig")] }

    before { mock(terminal).puts(json([], [])) }

    it('has no stray for a session in that dom') { sut.run }
  end

  context 'with a dom whose label is a link' do
    let(:label) { '/link' }
    let(:rows) { [row('one', 'finch', '/real')] }

    before do
      stub(File).realpath('/link') { '/real' }
      stub(File).realpath('/real') { '/real' }
      mock(terminal).puts(json([], []))
    end

    it('has no stray for a session in the real folder') { sut.run }
  end

  context 'with a dom whose folder is gone' do
    let(:label) { '/gone' }
    let(:rows) { [row('one', 'finch', '/gone')] }

    before do
      stub(File).realpath('/gone') { raise Errno::ENOENT }
      mock(terminal).puts(json([], []))
    end

    it('still has no stray for a session in that dom') { sut.run }
  end

  context 'without claude' do
    let(:rows) { raise Dude::Dudes::Claude::Missing }

    before { mock(terminal).abort(failed) { raise SystemExit } }

    it('exits 1 when claude is missing') { status }

    it('says on stderr when claude is missing') { status }
  end
end
