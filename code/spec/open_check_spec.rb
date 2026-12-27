RSpec.describe Spec::OpenCheck do
  let(:dirs) { ['/false', '/scenario'] }
  let(:only) { ['/false'] }

  def pass(path, allowed = dirs)
    Spec::OpenCheck.check(allowed, File.basename(path), path)
  end

  def refuse(name, path, allowed = dirs, msg = /zsh runs open from/)
    expect { Spec::OpenCheck.check(allowed, name, path) }.to raise_error(msg)
  end

  it('accepts the false bin') { expect(pass('/false/open')).to eq nil }

  it('accepts scenario bin') { expect(pass('/scenario/xdg-open')).to eq nil }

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
    let(:pairs) do
      [['open', '/false/open'], ['xdg-open', '/scenario/xdg-open']]
    end

    def go = Spec::OpenCheck.run(dirs, env, flags)

    before { mock(Spec::Path::Host).shell(env, 'zsh', *flags, probe) { found } }

    it('pairs each default name with its path') { expect(go).to eq pairs }

    context 'when zsh finds a path outside' do
      let(:found) { "/other/open\n" }
      let(:msg) do
        'path guard: zsh runs open from /other/open, ' \
          'not /false/open or /scenario/open'
      end

      it('refuses it') { expect { go }.to raise_error(msg) }
    end
  end
end
