require_relative '../refusal'

module Dude
  module Dudes
    class NoDude < Refusal
      def self.named(name, registry)
        new(text(name, registry))
      end

      def self.text(name, registry)
        return "no dude named #{name}" unless registry.removed_rows.key?(name)

        dom = registry.parentage.dom(name)
        return back(name, "dude dom #{dom} -rm") if dom_gone?(registry, dom)

        back(name, "dude #{name} on")
      end

      def self.back(name, cmd)
        "#{name} is removed, bring it back with: #{cmd}"
      end

      def self.dom_gone?(registry, dom)
        registry.all_doms.dig(dom, 'removed')
      end

      private_class_method :text, :back, :dom_gone?
    end
  end
end
