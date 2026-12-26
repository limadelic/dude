require_relative '../../spec_helper'
require 'dude/hooks'

describe Dude::Hooks::Recap do
  let(:bin) { '/opt/tools/dude' }
  let(:hook) { Dude::Hooks::RECAP }
  let(:sut) { described_class.new(bin, hook) }
  let(:bare) { { 'type' => 'command', 'command' => 'dude recap' } }
  let(:mine) { { 'type' => 'command', 'command' => 'mine save' } }
  let(:words) { { 'type' => 'command', 'command' => 'dude recap extra' } }
  let(:ours) { { 'type' => 'command', 'command' => "#{bin} recap" } }

  it 'adds one bare group when there is no recap' do
    expect(sut.place([])).to eq([{ 'hooks' => [ours] }])
  end

  it 'keeps the first bare group in place and aims it' do
    groups = [{ 'hooks' => [mine] }, { 'hooks' => [bare] }]
    expect(sut.place(groups))
      .to eq([{ 'hooks' => [mine] }, { 'hooks' => [ours] }])
  end

  it 'takes a bare line out of a matcher group and keeps its user hook' do
    groups = [{ 'matcher' => 'manual', 'hooks' => [mine, bare] }]
    expect(sut.place(groups)).to eq(
      [{ 'matcher' => 'manual', 'hooks' => [mine] }, { 'hooks' => [ours] }]
    )
  end

  it 'keeps a recap with words' do
    groups = [{ 'matcher' => 'manual', 'hooks' => [words] }]
    expect(sut.place(groups)).to eq(groups + [{ 'hooks' => [ours] }])
  end

  it 'keeps one bare group when two bare groups have no matcher' do
    groups = [{ 'hooks' => [bare] }, { 'hooks' => [bare] }]
    expect(sut.place(groups)).to eq([{ 'hooks' => [ours] }])
  end

  it 'keeps the user hook in its group and ours once' do
    groups = [{ 'hooks' => [mine, bare] }, { 'hooks' => [bare] }]
    expect(sut.place(groups)).to eq([{ 'hooks' => [mine, ours] }])
  end

  it 'takes every bare line out on clear and drops empty groups' do
    groups = [{ 'matcher' => 'auto', 'hooks' => [bare] }, { 'hooks' => [mine] }]
    expect(sut.clear(groups)).to eq([{ 'hooks' => [mine] }])
  end
end
