require_relative '../../../spec_helper'
require 'dude/claude/settings/yes'

module Dude
  module Claude
    module Settings
      describe Yes do
        let(:sut) { described_class.new(file: file) }
        let(:file) { Object.new }

        before { stub(file).read { data } }

        context 'when settings say yes' do
          let(:data) { { 'skipDangerousModePermissionPrompt' => true } }

          it('is yes') { expect(sut.yes?).to be true }
        end

        context 'when settings are missing' do
          let(:data) { nil }

          it('is no') { expect(sut.yes?).to be false }
        end
      end
    end
  end
end
