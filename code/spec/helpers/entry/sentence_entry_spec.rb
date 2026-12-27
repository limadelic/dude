require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/cli'

describe Dude::Helpers::Cli, '.help' do
  include RR::DSL

  let(:shell) { Thor::Shell::Basic.new }
  let(:line) { /^Sentence commands: sing$/ }
  let(:help) { expect { described_class.help(shell) } }

  before { mock(Dude::Grammar::Sentence).verbs.with_no_args { 'sing' } }

  it('says the sentence commands') { help.to output(line).to_stdout }
end
