RSpec.describe Spec::OpenCheck do
  let(:false_dir) { Dir.mktmpdir }
  let(:scenario_bin) { Dir.mktmpdir }
  let(:dirs) { [false_dir, scenario_bin] }

  it 'accepts an opener from the false bin' do
    path = File.join(false_dir, 'open')
    expect { Spec::OpenCheck.check(dirs, 'open', path) }.not_to raise_error
  end

  it 'accepts an opener from the scenario bin' do
    path = File.join(scenario_bin, 'xdg-open')
    expect { Spec::OpenCheck.check(dirs, 'xdg-open', path) }.not_to raise_error
  end

  it 'refuses the real open' do
    real = %w[/usr/bin open].join('/')
    expect { Spec::OpenCheck.check(dirs, 'open', real) }
      .to raise_error(/zsh runs open from/)
  end

  it 'refuses an opener from any other folder' do
    path = File.join(Dir.mktmpdir, 'open')
    expect { Spec::OpenCheck.check(dirs, 'open', path) }
      .to raise_error(/zsh runs open from/)
  end

  it 'refuses the scenario bin when only the false bin is allowed' do
    path = File.join(scenario_bin, 'open')
    expect { Spec::OpenCheck.check([false_dir], 'open', path) }
      .to raise_error(/zsh runs open from/)
  end

  it 'refuses when the shell finds no opener' do
    expect { Spec::OpenCheck.check(dirs, 'open', nil) }
      .to raise_error(/zsh runs open from nothing/)
  end

  it 'checks security in a guide scenario' do
    expect(Spec::OpenCheck::GUIDE).to include('security')
  end
end
