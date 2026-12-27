require 'etc'

RSpec.describe Spec::Home do
  include RR::DSL

  let(:made) { '/spec/made/up' }
  let(:env) { { 'ZDOTDIR' => 'made-up' } }

  before { Spec::Home.set(env, made) }

  it 'makes HOME not the real home' do
    expect(env.fetch('HOME')).not_to eq(Etc.getpwuid.dir)
  end

  it 'makes HOME the folder it is given' do
    expect(env['HOME']).to eq(made)
  end

  it 'makes TMPDIR the folder it is given' do
    expect(env['TMPDIR']).to eq(made)
  end

  it 'puts the pomo status file in that folder' do
    expect(env['POMO_STATUS_FILE']).to eq("#{made}/pomo.status")
  end

  it 'sets GEM_HOME to the gem dir' do
    expect(env['GEM_HOME']).to eq(Gem.dir)
  end

  it 'sets GEM_PATH to the gem path' do
    expect(env['GEM_PATH']).to eq(Gem.path.join(File::PATH_SEPARATOR))
  end

  it 'leaves the process HOME at the folder spec_helper made' do
    expect(ENV['HOME']).to eq(Spec::Home.dir)
  end

  it 'takes ZDOTDIR out of the environment' do
    expect(env).not_to have_key('ZDOTDIR')
  end

  describe 'the shell' do
    let(:zdotdir) { '/made/shell' }
    let(:env) { { 'GIT_INDEX_FILE' => 'index' } }

    before { Spec::Home.shell(zdotdir, env) }

    it 'sets ZDOTDIR to the shell folder' do
      expect(env['ZDOTDIR']).to eq(zdotdir)
    end

    it 'takes GIT_INDEX_FILE out of the environment' do
      expect(env).not_to have_key('GIT_INDEX_FILE')
    end
  end
end
