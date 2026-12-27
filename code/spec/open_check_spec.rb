RSpec.describe Spec::OpenCheck do
  let(:dirs) { ['/false', '/scenario'] }
  let(:only) { ['/false'] }

  def pass(name, path, allowed = dirs)
    expect { Spec::OpenCheck.check(allowed, name, path) }.not_to raise_error
  end

  def refuse(name, path, allowed = dirs, msg = /zsh runs open from/)
    expect { Spec::OpenCheck.check(allowed, name, path) }.to raise_error(msg)
  end

  it('accepts the false bin') { pass('open', '/false/open') }

  it('accepts the scenario bin') { pass('xdg-open', '/scenario/xdg-open') }

  it('refuses the real open') { refuse('open', %w[/usr/bin open].join('/')) }

  it('refuses a folder outside') { refuse('open', '/other/open') }

  it('refuses the scenario bin') { refuse('open', '/scenario/open', only) }

  it('refuses no opener') { refuse('open', nil, dirs, /from nothing/) }

  it('names the path guard') { refuse('open', '/x', dirs, /path guard/) }

  it('joins the folders by or') { refuse('open', '/x', dirs, %r{or /scenario}) }

  describe '.run' do
    include RR::DSL

    let(:env) { { 'PATH' => '/false' } }
    let(:flags) { ['-l'] }
    let(:probe) { 'command -v open xdg-open' }
    let(:found) { "/false/open\n/scenario/xdg-open\n" }

    def go = Spec::OpenCheck.run(dirs, env, flags)

    before { mock(Spec::Path::Host).shell(env, 'zsh', *flags, probe) { found } }

    it('checks each default name') { expect { go }.not_to raise_error }

    context 'when zsh finds a path outside' do
      let(:found) { "/other/open\n" }

      it('refuses it') { expect { go }.to raise_error(/zsh runs open from/) }
    end
  end
end
