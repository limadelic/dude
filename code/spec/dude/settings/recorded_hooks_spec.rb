require_relative '../../spec_helper'
require 'dude/settings/recorded_hooks'

describe Dude::Settings::RecordedHooks do
  let(:mine) { { 'event' => 'PreCompact', 'command' => '/x/dude recap' } }
  let(:hooks) do
    {
      'PreCompact' => [
        { 'hooks' => [{ 'type' => 'command', 'command' => '/x/dude recap' }] }
      ],
      'Stop' => [
        { 'hooks' => [{ 'type' => 'command', 'command' => '~/mine.sh' }] }
      ]
    }
  end
  let(:sut) { described_class.new([mine]) }

  it 'takes out a recorded line and its empty event' do
    expect(sut.strip('hooks' => hooks)).to eq(
      'hooks' => {
        'Stop' => [
          { 'hooks' => [{ 'type' => 'command', 'command' => '~/mine.sh' }] }
        ]
      }
    )
  end

  it 'takes out the hooks key when it gets empty' do
    expect(sut.strip('hooks' => hooks.slice('PreCompact'))).to eq({})
  end

  it 'keeps the other keys in order' do
    data = { 'theme' => 'dark', 'hooks' => hooks.slice('PreCompact') }
    expect(sut.strip(data)).to eq('theme' => 'dark')
  end

  it 'keeps the other entries of a group' do
    group = {
      'hooks' => [
        { 'type' => 'command', 'command' => '/x/dude recap' },
        { 'type' => 'command', 'command' => '~/mine.sh' }
      ]
    }
    data = { 'hooks' => { 'PreCompact' => [group] } }
    expect(sut.strip(data)).to eq(
      'hooks' => {
        'PreCompact' => [
          { 'hooks' => [{ 'type' => 'command', 'command' => '~/mine.sh' }] }
        ]
      }
    )
  end

  it 'matches the matcher too' do
    line = { 'event' => 'PreCompact', 'matcher' => 'auto', 'command' => 'c' }
    data = {
      'hooks' => {
        'PreCompact' => [
          { 'matcher' => 'manual', 'hooks' => [{ 'command' => 'c' }] }
        ]
      }
    }
    expect(described_class.new([line]).strip(data)).to eq(data)
  end

  it 'changes nothing when no line is recorded' do
    data = { 'hooks' => { 'Stop' => [] }, 'theme' => 'dark' }
    expect(described_class.new([]).strip(data)).to eq(data)
  end

  it 'keeps an event that was empty before' do
    data = { 'hooks' => { 'Stop' => [] } }
    expect(sut.strip(data)).to eq(data)
  end

  it 'works when there is no hooks key' do
    expect(sut.strip('theme' => 'dark')).to eq('theme' => 'dark')
  end

  it 'keeps a null event as it is' do
    data = { 'hooks' => { 'PreCompact' => nil } }
    expect(sut.strip(data)).to eq(data)
  end
end

describe Dude::Settings::RecordedHooks, 'an entry the user changed' do
  it 'keeps an entry with a key dude did not write' do
    line = { 'event' => 'PreCompact', 'command' => '/x/dude recap' }
    data = {
      'hooks' => {
        'PreCompact' => [
          {
            'hooks' => [
              {
                'type' => 'command', 'command' => '/x/dude recap',
                'timeout' => 5
              }
            ]
          }
        ]
      }
    }
    expect(described_class.new([line]).strip(data)).to eq(data)
  end
end
