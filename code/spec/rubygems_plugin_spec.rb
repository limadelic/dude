require_relative '../lib/dude/uninstall'

RSpec.describe 'rubygems plugin' do
  include RR::DSL

  let(:uninstaller) { Struct.new(:spec).new(Struct.new(:name).new('duder')) }

  let(:hook) do
    block = nil
    stub(Gem).pre_uninstall { |&hook| block = hook }
    load File.expand_path('../lib/rubygems_plugin.rb', __dir__)
    block
  end

  it 'runs the uninstall when one duder is installed' do
    stub(Gem::Specification).find_all_by_name('duder') { [:one] }
    mock(Dude::Uninstall).run
    hook.call(uninstaller)
  end

  it 'skips the uninstall when two duders are installed' do
    stub(Gem::Specification).find_all_by_name('duder') { [:one, :two] }
    dont_allow(Dude::Uninstall).run
    expect { hook.call(uninstaller) }.not_to output.to_stderr
  end
end
