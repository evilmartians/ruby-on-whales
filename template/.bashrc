alias be="bundle exec"
<% if agents.include?("claude") %>
alias clauder="claude --dangerously-skip-permissions"
<% end %>
export PROMPT_DIRTRIM=2
export PS1='[🐳 \[\e[36m\]\w\[\e[0m\]] '
