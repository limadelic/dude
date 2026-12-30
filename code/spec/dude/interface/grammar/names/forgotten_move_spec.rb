require_relative '../../../../spec_helper'
require 'dude/interface/grammar/names/forgotten_move'

module Dude
  module Interface
    module Grammar
      describe Names::ForgottenMove do
        let(:roster) { { 'otter' => {}, 'lime.birch' => {} } }
        let(:registry) { Object.new }

        before { stub(registry).roster { roster } }

        def check(args)
          described_class.new(args, registry).check!
        rescue Refusal => e
          e.message
        end

        {
          'otter dom plum' => 'move it with: dude otter mv dom plum',
          '@otter dom plum' => 'move it with: dude otter mv dom plum'
        }.each do |args, text|
          it("refuses #{args}") { expect(check(args.split)).to eq(text) }
        end

        [
          'otter mv dom plum', 'dom plum', 'nope dom plum', 'on dom plum',
          'new dom plum', 'cat dom plum', 'otter dom ls'
        ].each do |args|
          it("lets #{args} pass") { expect(check(args.split)).to be_nil }
        end
      end
    end
  end
end
