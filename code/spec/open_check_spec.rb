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
end
