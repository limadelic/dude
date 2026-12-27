require_relative '../../spec_helper'
require 'dude/hooks'

describe Dude::Hooks::Line do
  let(:bin) { '/opt/tools/dude' }
  let(:sut) { described_class.new(bin, Dude::Hooks::RECAP) }
  let(:bare) { { 'type' => 'command', 'command' => 'dude recap' } }
  let(:mine) { { 'type' => 'command', 'command' => 'mine save' } }
  let(:prompt) { { 'type' => 'prompt', 'prompt' => 'mine' } }
  let(:words) { { 'type' => 'command', 'command' => 'dude recap extra' } }
  let(:ours) { { 'type' => 'command', 'command' => "#{bin} recap" } }

  def place(*groups) = sut.place(groups)

  def group(*hooks) = { 'hooks' => hooks }

  def manual(*hooks) = { 'matcher' => 'manual', 'hooks' => hooks }

  def under(matcher, command)
    group('type' => 'command', 'command' => command).merge('matcher' => matcher)
  end

  it 'adds one bare group when there is no recap' do
    expect(place).to eq([group(ours)])
  end

  it 'keeps the first bare group in place and aims it' do
    expect(place(group(mine), group(bare))).to eq([group(mine), group(ours)])
  end

  it 'takes a bare line out of a matcher group and keeps its user hook' do
    expect(place(manual(mine, bare))).to eq([manual(mine), group(ours)])
  end

  it 'keeps a recap with words' do
    expect(place(manual(words))).to eq([manual(words), group(ours)])
  end

  it 'keeps a user hook with no command' do
    expect(place(group(prompt))).to eq([group(prompt), group(ours)])
  end

  it 'keeps one bare group when two bare groups have no matcher' do
    expect(place(group(bare), group(bare))).to eq([group(ours)])
  end

  it 'keeps the user hook in its group and ours once' do
    expect(place(group(mine, bare), group(bare))).to eq([group(mine, ours)])
  end

  [
    ['/opt/tools/dude recap', 'auto|manual'],
    ['dude recap', 'auto|manual'],
    ['/opt/homebrew/bin/dude recap', 'auto|manual'],
    ['/opt/tools/dude recap', 'auto'],
    ['/opt/homebrew/bin/dude recap', 'manual']
  ].each do |command, matcher|
    it "moves #{command} out of #{matcher} to one bare line" do
      expect(place(under(matcher, command))).to eq([group(ours)])
    end
  end

  it 'takes every bare line out on clear and drops empty groups' do
    expect(sut.clear([manual(bare), group(mine)])).to eq([group(mine)])
  end
end
