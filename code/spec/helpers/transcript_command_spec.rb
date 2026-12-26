require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/transcript_command'

describe Dude::Helpers::TranscriptCommand do
  it 'aborts with 1 when a name follows a transcript word' do
    expect_abort("transcript takes no name\n") do
      described_class.start(%w[dew])
    end
  end
end
