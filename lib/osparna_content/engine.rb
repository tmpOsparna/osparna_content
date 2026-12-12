# frozen_string_literal: true

module OsparnaContent
  class Engine < ::Rails::Engine
    isolate_namespace OsparnaContent if false

    initializer "osparna_content.helper" do
      ActiveSupport.on_load(:action_view) { include OsparnaContent::Helper }
    end

    initializer "osparna_content.assets" do |app|
      app.config.assets.precompile += %w[osparna_content.css] if app.config.respond_to?(:assets)
    end
  end
end
