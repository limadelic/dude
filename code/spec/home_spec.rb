require 'etc'

RSpec.describe Spec::Home do
  include RR::DSL

  let(:made) { '/spec/made/up' }
  let(:env) { { 'ZDOTDIR' => 'made-up' } }
  let(:real) { Etc.getpwuid.dir }
  let(:dir) { Spec::Home.dir }
  let(:pomo) { "#{made}/pomo.status" }
  let(:status) { env['POMO_STATUS_FILE'] }
  let(:gem_path) { Gem.path.join(File::PATH_SEPARATOR) }

  before { Spec::Home.set(env, made) }

  it('HOME is not the real home') { expect(env.fetch('HOME')).not_to eq(real) }
  it('makes HOME the folder it is given') { expect(env['HOME']).to eq(made) }
  it('makes TMPDIR the folder given') { expect(env['TMPDIR']).to eq(made) }
  it('puts the pomo status in that folder') { expect(status).to eq(pomo) }
  it('sets GEM_HOME to the gem dir') { expect(env['GEM_HOME']).to eq(Gem.dir) }
  it('sets GEM_PATH') { expect(env['GEM_PATH']).to eq(gem_path) }
  it('process HOME is the made home') { expect(ENV['HOME']).to eq(dir) }
  it('takes ZDOTDIR out') { expect(env).not_to have_key('ZDOTDIR') }

  describe 'the shell' do
    let(:zdotdir) { '/made/shell' }
    let(:env) { { 'GIT_INDEX_FILE' => 'index' } }

    before { Spec::Home.shell(zdotdir, env) }

    it('sets ZDOTDIR to the shell') { expect(env['ZDOTDIR']).to eq(zdotdir) }
    it('drops GIT_INDEX_FILE') { expect(env).not_to have_key('GIT_INDEX_FILE') }
  end
end
