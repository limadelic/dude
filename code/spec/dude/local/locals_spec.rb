require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/locals'

describe Dude::Local::Locals do
  include RR::DSL

  let(:sut) { described_class.new('otter', dudes) }
  let(:dir) { '/fixture/fig/.claude/silos/otter' }
  let(:path) { "#{dir}/CLAUDE.local.md" }
  let(:files) { { path => text } }
  let(:text) { "# otter\n\nSome notes.\n" }
  let(:dudes) do
    {
      'otter' => { 'id' => 'o1', 'type' => 'core' },
      'otter ⑂ dew' => { 'id' => 'o2', 'fork' => 'dew', 'parent' => 'otter' },
      'lark' => { 'id' => 'l1', 'type' => 'core' },
      'lark ⑂ dew' => { 'id' => 'l2', 'fork' => 'dew', 'parent' => 'lark' }
    }
  end
  let(:section) do
    "## Locals\n\n- dew: #{dir}/CLAUDE.local.dew.md\n\n"
  end

  before do
    stub(Dude::Local::Folder).new('otter') { Struct.new(:path).new(dir) }
    stub(File).directory?(dir) { true }
    stub(File).read { |file| files.fetch(file) { raise Errno::ENOENT } }
    stub(File).write { |file, content| files[file] = content }
  end

  it 'puts the section first when the file has none' do
    sut.call
    expect(files[path]).to eq("#{section}# otter\n\nSome notes.\n")
  end

  it 'replaces the section in place and keeps the other bytes' do
    files[path] = "# otter\n\n## Locals\n\n- old: x.md\n\n## Notes\n\nKeep.\n"
    sut.call
    expect(files[path]).to eq(
      "# otter\n\n#{section}## Notes\n\nKeep.\n"
    )
  end

  it 'lists each live fork of the core in roster order' do
    dudes['otter ⑂ fog'] = {
      'id' => 'o3', 'fork' => 'fog', 'parent' => 'otter'
    }
    sut.call
    expect(files[path]).to include(
      "- dew: #{dir}/CLAUDE.local.dew.md\n" \
      "- fog: #{dir}/CLAUDE.local.fog.md\n"
    )
  end

  it 'leaves out a removed fork' do
    dudes['otter ⑂ dew']['removed'] = true
    sut.call
    expect(files[path]).to eq("# otter\n\nSome notes.\n")
  end

  it 'takes the section out when no live fork is left' do
    files[path] = "# otter\n\n#{section}## Notes\n\nKeep.\n"
    dudes.delete('otter ⑂ dew')
    sut.call
    expect(files[path]).to eq("# otter\n\n## Notes\n\nKeep.\n")
  end

  it 'writes nothing when the text is the same' do
    files[path] = "#{section}# otter\n\nSome notes.\n"
    dont_allow(File).write
    sut.call
  end

  it 'writes nothing when the core has no folder' do
    stub(File).directory?(dir) { false }
    dont_allow(File).write
    sut.call
  end

  it 'writes nothing when the folder of the core is nil' do
    stub(Dude::Local::Folder).new('otter') { Struct.new(:path).new(nil) }
    dont_allow(File).write
    sut.call
  end
end
