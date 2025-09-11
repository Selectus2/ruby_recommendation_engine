# frozen_string_literal: true

require "ruby_llm"

module Recommendation
  class LLMPresenter
    def initialize(user, recommendations)
      @user = user
      @recommendations = recommendations
    end

    def present
      # create chat client for llama3.2
      llama_chat = RubyLLM.chat(
        model: "llama3.2:latest",
        provider: :ollama
      )
      print("Prompt sent to LLM:\n#{build_prompt}\n\n")
      response = llama_chat.ask(build_prompt)
      response.to_s
    end

    private

    def build_prompt
      <<~PROMPT
        You are a helpful product recommendation assistant.

        The user is: #{@user.name} (id: #{@user.id})

        Recommended products for this user:
        #{@recommendations.map { |p| "- #{p.name} ($#{p.price / 100.0})" }.join("\n")}

        Please generate a short, friendly natural-language message recommending
        these products to the user.
      PROMPT
    end
  end
end
