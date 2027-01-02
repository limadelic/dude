module Dude
  module Dudes
    module Dom
      shared_context 'with the doms of the store' do
        let(:sut) { described_class.new(registry) }
        let(:registry) { Object.new }
        let(:alpha_path) { '/home/user/dev/alpha' }
        let(:dude_doms) do
          {
            'alpha' => {
              'label' => '~/dom/alpha🅰',
              'path' => alpha_path,
              'don' => 'alpha'
            },
            'beta' => { 'label' => "~/dom/beta🏝\uFE0F" }
          }
        end

        before do
          stub(registry).load
          stub(registry).all_doms { dude_doms }
          dont_allow(Files).exist?
          dont_allow(Files).write
        end
      end
    end
  end
end
