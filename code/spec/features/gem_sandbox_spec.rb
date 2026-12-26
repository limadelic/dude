require_relative '../../features/support/run/gem_sandbox'

RSpec.describe GemSandbox do
  let(:root) do
    Dir.mktmpdir('gem_sandbox').tap { FileUtils.mkdir_p(File.join(_1, 'tmp')) }
  end

  def env(**changes)
    {
      'HOME' => File.join(root, 'home'),
      'GEM_HOME' => File.join(root, 'gems'),
      'GEM_PATH' => File.join(root, 'gems'),
      'TMPDIR' => File.join(root, 'tmp')
    }.merge(changes)
  end

  def check(**changes)
    GemSandbox.check!(env(**changes), root)
  end

  it 'passes a good env' do
    expect { check }.not_to raise_error
  end

  it 'raises on a real HOME' do
    expect { check('HOME' => Dir.home) }
      .to raise_error(/HOME is not under .*#{Regexp.escape(Dir.home)}/)
  end

  it 'raises on a real GEM_HOME' do
    expect { check('GEM_HOME' => Dir.home) }
      .to raise_error(/GEM_HOME is not under/)
  end

  it 'raises on a GEM_PATH with one real entry next to a good one' do
    path = [File.join(root, 'gems'), Dir.home].join(File::PATH_SEPARATOR)
    expect { check('GEM_PATH' => path) }.to raise_error(/GEM_PATH is not under/)
  end

  it 'raises when GEM_HOME is missing' do
    expect { check('GEM_HOME' => nil) }.to raise_error(/GEM_HOME is not under/)
  end
end
