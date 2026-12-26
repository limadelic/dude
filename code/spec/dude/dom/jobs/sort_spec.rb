require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/sort'
require_relative '../../../../lib/dude/helpers/cli'

describe Dude::Dom::Jobs::Sort do
  include RR::DSL

  let(:sut) { described_class.new(dom) }
  let(:dom) { 'zoo' }
  let(:home) { '/fixture/home' }
  let(:label) { "#{home}/dom/zoo🦁" }
  let(:other_label) { "#{home}/dom/other🐘" }
  let(:jobs) { "#{home}/.claude/jobs" }
  let(:doms) { { dom => { 'label' => label } } }
  let(:registry) { Object.new }
  let(:files) { {} }
  let(:earlier) { '2026-10-01T00:00:00.000Z' }
  let(:created) { '2026-11-01T00:00:00.000Z' }
  let(:later) { '2026-11-02T00:00:00.000Z' }

  before do
    stub(Dir).home { home }
    stub(Dir).glob { |pattern| glob(pattern) }
    mock(Dude::Transcript::DudeRegistry).new { registry }.times(1)
    stub(registry).load
    stub(registry).doms { doms }
    stub(registry).all_doms { doms }
    stub(registry).roster { {} }
    stub(registry).parentage { Dude::Dudes::Parentage.new({}) }
    stub(File).exist? { |path| files.key?(path) }
    stub(File).read { |path| files.fetch(path) }
    stub(File).write { |path, content| files[path] = content }
  end

  def glob(pattern)
    pattern == "#{jobs}/*/state.json" ? state_files : []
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

  describe 'case' do
    before do
      job('upper', name: 'zoo.B')
      job('lower', name: 'zoo.a')
    end

    it 'puts capitals before small letters' do
      sut.call
      expect(written).to eq(%w[upper lower])
    end
  end

  describe 'label with a space' do
    let(:label) { "#{home}/dom/zoo  🦁" }

    before do
      job('zed', name: 'zoo.z', order: 1)
      job('a', name: 'zoo.a', order: 2)
    end

    it 'numbers the sessions under the label' do
      sut.call
      expect(written).to eq(%w[a zed])
    end
  end

  describe 'forked dom' do
    let(:dom) { 'zoo ⑂ feat' }
    let(:label) { "#{home}/dom/zoo  🔴" }
    let(:fork_label) { "#{home}/dom/zoo ⑂ feat" }
    let(:doms) do
      { dom => { 'label' => fork_label }, 'zoo' => { 'label' => label } }
    end

    before do
      job('fork', name: 'zoo.x', cwd: fork_label)
      job('parent', name: 'zoo.a', cwd: label, order: 5)
    end

    it 'numbers the fork sessions' do
      sut.call
      expect(files["#{jobs}/fork/order"]).to eq('1')
    end

    it 'leaves the parent as it is' do
      sut.call
      expect(files["#{jobs}/parent/order"]).to eq('5')
    end

    describe 'parent dom' do
      let(:dom) { 'zoo' }

      it 'does not number the sessions of the fork' do
        sut.call
        expect(files["#{jobs}/fork/order"]).to be_nil
      end
    end
  end

  describe 'row in a subfolder' do
    let(:doms) { { dom => { 'label' => label, 'path' => label } } }
    let(:owner) { Object.new }
    let(:file) { Object.new }
    let(:mover) { Object.new }
    let(:placed) { [] }

    before do
      stub(registry).parentage { owner }
      stub(owner).dom { dom }
      stub(Dude::Dudes::Birth::TranscriptFile).new { file }
      stub(file).exist? { true }
      stub(Dude::Dom::Jobs::Move).new do |_, _, **opts|
        placed << opts[:place] && mover
      end
      stub(mover).call
      job('sub', name: 'zoo.s', cwd: "#{label}/sub")
    end

    it 'keeps the row in its subfolder' do
      sut.call
      expect(placed).to eq(["#{label}/sub"])
    end
  end

  describe 'don' do
    let(:store) { Object.new }

    before do
      stub(Dude::Dom::Store).new { store }
      stub(store).load { [{ 'name' => dom, 'path' => label }] }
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

  describe 'don marked in the roster' do
    let(:doms) { { 'zoo' => { 'don' => 'el', 'label' => label } } }

    before do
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

  describe 'dom without a row' do
    let(:doms) { {} }

    it 'raises a dom error and writes nothing' do
      job('zoo', name: 'zoo')
      expect { sut.call }.to raise_error(
        Dude::Dom::Unknown,
        'dom error: no label for zoo'
      )
      expect(written).to be_empty
    end
  end
end
