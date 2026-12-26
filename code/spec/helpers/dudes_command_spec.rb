require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/dudes_command'

describe Dude::Helpers::DudesCommand do
  it 'aborts with 1 when a name follows a dudes word' do
    expect_abort("dudes takes no name\n") { described_class.start(%w[dew]) }
  end
end
