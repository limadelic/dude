require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/sort'
require_relative '../../../lib/dude/helpers/cli'

describe Dude::Dom::Sort do
  include RR::DSL

  let(:sut) { described_class.new(dom) }
  let(:dom) { 'zoo' }
  let(:home) { '/fixture/home' }
  let(:label) { "#{home}/dom/zoo🦁" }
  let(:other_label) { "#{home}/dom/other🐘" }
  let(:jobs) { "#{home}/.claude/jobs" }
  let(:labels) { [label] }
  let(:files) { {} }
  let(:earlier) { '2026-10-01T00:00:00.000Z' }
  let(:created) { '2026-11-01T00:00:00.000Z' }
  let(:later) { '2026-11-02T00:00:00.000Z' }

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| glob(pattern) }
    stub(File).exist? { |path| files.key?(path) }
    stub(File).read { |path| files.fetch(path) }
    stub(File).write { |path, content| files[path] = content }
  end

  def glob(pattern)
    case pattern
    when "#{home}/dom/#{dom}*" then labels
    when "#{jobs}/*/state.json" then state_files
    else []
    end
  end

  def state_files
    files.keys.select { |path| path.end_with?('/state.json') }
  end

  def job(id, name:, cwd: label, order: nil, created_at: created)
    dir = "#{jobs}/#{id}"
    state = { 'name' => name, 'cwd' => cwd, 'createdAt' => created_at }
    files["#{dir}/state.json"] = JSON.generate(state)
    files["#{dir}/order"] = order.to_s if order
  end

  def written
    files
      .select { |path, _| path.end_with?('/order') }
      .sort_by { |_, number| number.to_i }
      .map { |path, _| File.basename(File.dirname(path)) }
  end

  describe 'sort' do
    before do
      job('zed', name: 'zed', order: 1)
      job('b', name: 'zoo.b', order: 2)
      job('a', name: 'zoo.a', order: 3)
      job('ant', name: 'ant', order: 4)
      job('nameless', name: nil, created_at: earlier)
    end

    it 'puts dom-name rows first, each part by name, nameless rows last' do
      sut.call
      expect(written).to eq(%w[a b ant zed nameless])
    end

    it 'skips a job dir with no state.json and sorts the others' do
      files["#{jobs}/broken/tmp"] = ''
      sut.call
      expect(written).to eq(%w[a b ant zed nameless])
    end

    it 'never touches a job in another dom' do
      job('other', name: 'other', cwd: other_label, order: 9)
      sut.call
      expect(files["#{jobs}/other/order"]).to eq('9')
    end
  end

  describe 'registry' do
    let(:registry) { Object.new }

    before do
      stub(registry).load
      stub(registry).doms { {} }
      stub(registry).roster { {} }
      mock(Dude::Transcript::SiloRegistry).new { registry }.times(1)
      job('zed', name: 'zoo.z', order: 1)
      job('a', name: 'zoo.a', order: 2)
      job('b', name: 'el.b', order: 3)
    end

    it 'builds one registry for the whole sort' do
      sut.call
    end
  end

  describe 'case' do
    before do
      job('upper', name: 'zoo.B')
      job('lower', name: 'zoo.a')
    end

    it 'sorts names case-insensitive' do
      sut.call
      expect(written).to eq(%w[lower upper])
    end
  end

  describe 'label' do
    let(:labels) { ["#{home}/dom/zoo", label] }

    it 'sorts the jobs under the emoji label, not the bare name' do
      job('kent', name: 'zoo.kent', cwd: label)
      sut.call
      expect(written).to eq(%w[kent])
    end
  end

  describe 'don' do
    let(:store) { Object.new }

    before do
      stub(Dude::Dom::Store).new { store }
      stub(store).saved { [{ 'name' => dom, 'path' => label }] }
      stub(store).path_of { |entry| entry['path'] }
      files["#{label}/CLAUDE.md"] = "# zoo\n\n| @el | don |\n"
      job('zed', name: 'zoo.z')
      job('elk', name: 'el.k')
    end

    it 'puts the rows of the don name first' do
      sut.call
      expect(written).to eq(%w[elk zed])
    end
  end

  describe 'don marked in silos.json' do
    let(:registry) { Object.new }

    before do
      stub(Dude::Transcript::SiloRegistry).new { registry }
      stub(registry).load
      stub(registry).doms { { 'zoo' => { 'don' => 'el' } } }
      job('zed', name: 'zoo.z')
      job('elk', name: 'el.k')
    end

    it 'ranks the rows of the marked don first' do
      sut.call
      expect(written).to eq(%w[elk zed])
    end
  end

  describe 'no CLAUDE.md' do
    before do
      job('zed', name: 'zoo.z')
      job('elk', name: 'el.k')
    end

    it 'ranks by the dom name' do
      sut.call
      expect(written).to eq(%w[zed elk])
    end
  end

  describe 'label that only a longer name matches' do
    let(:dom) { 'zo' }

    it 'raises unknown' do
      expect { sut.call }.to raise_error(Dude::Dom::Unknown)
    end
  end

  describe 'unknown dom' do
    let(:labels) { [] }

    it 'raises a dom error and writes nothing' do
      job('zoo', name: 'zoo')
      expect { sut.call }.to raise_error(
        Dude::Dom::Unknown,
        'dom error: no ~/dom/zoo*'
      )
      expect(written).to be_empty
    end
  end
end

describe Dude::Helpers::DomCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:sort) { Object.new }

  before do
    stub(Dude::Dom::Sort).new('zoo') { sort }
  end

  it 'runs the sort for the named dom' do
    mock(sort).call
    sut.dom('zoo', 'sort')
  end

  it 'exits 1 when the dom is unknown' do
    stub(sort).call { raise Dude::Dom::Unknown, 'dom error: no ~/dom/zoo*' }
    expect { sut.dom('zoo', 'sort') }.to raise_error(SystemExit) do |error|
      expect(error.status).to eq(1)
    end
  end
end
