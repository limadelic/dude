require_relative '../../spec_helper'
require 'dude/settings/swap'

describe Dude::Settings::Swap do
  include RR::DSL

  let(:sut) { described_class.new(dirs: dirs, temp: temp, files: files) }
  let(:dirs) { Object.new }
  let(:temp) { Object.new }
  let(:files) { Object.new }
  let(:file) { Object.new }

  before do
    mock(dirs).mkdir_p('/h').ordered
    mock(temp).create(%w[.settings .tmp], '/h').yields(file).ordered
    stub(file).path { '/h/temp' }
  end

  before do
    mock(file).chmod(0o600).ordered
    mock(file).binmode.ordered
    mock(file).write('{}').ordered
    mock(file).close.ordered
    mock(files).rename('/h/temp', '/h/a.json').ordered
  end

  it 'closes a temp file beside the target, then renames it' do
    sut.write('/h/a.json', '{}', 0o600)
  end
end
