require 'dude/guide/respawn_mode'

RSpec.describe Dude::Guide::RespawnMode do
  def ask(saved, settings)
    described_class.new('walter', saved, settings).question
  end

  def text(saved, settings)
    "This starts walter again. dude passes no permission mode: Claude " \
      "can use the saved one (#{saved}) or the one in its settings " \
      "(#{settings}). y/n"
  end

  it 'says prompts on for default' do
    expect(ask('default', 'default')).to eq text('prompts on', 'prompts on')
  end

  it 'says no prompts for bypassPermissions' do
    expect(ask('bypassPermissions', 'plan')).to eq text('no prompts', 'plan')
  end

  it 'says not known for unreadable settings' do
    expect(ask('plan', :unknown)).to eq text('plan', 'not known')
  end

  it 'reads the skip flag as bypassPermissions' do
    expect(described_class.saved(%w[--dangerously-skip-permissions])).to eq(
      'bypassPermissions'
    )
  end

  it 'reads the mode flag' do
    expect(described_class.saved(%w[--permission-mode plan])).to eq 'plan'
  end

  it 'has no saved mode without flags' do
    expect(described_class.saved([])).to be_nil
  end
end
