#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

plugin() {
  claude plugin marketplace add "$1" >/dev/null 2>&1 || true
  claude plugin install "$2"
  claude plugin update "$2" >/dev/null
  [ -z "${3:-}" ] || bunx skills add "$3" -g -y -a "${OTHERS[@]}" -s '*'
}

plugin obra/superpowers superpowers@superpowers-dev obra/superpowers
plugin anthropics/claude-plugins-official frontend-design@claude-plugins-official https://github.com/anthropics/claude-plugins-official/tree/main/plugins/frontend-design
plugin JuliusBrussee/caveman caveman@caveman JuliusBrussee/caveman
plugin DietrichGebert/ponytail ponytail@ponytail DietrichGebert/ponytail
plugin Egonex-AI/Understand-Anything understand-anything@understand-anything https://github.com/Egonex-AI/Understand-Anything/tree/main/understand-anything-plugin
plugin mvanhorn/last30days-skill last30days@last30days-skill mvanhorn/last30days-skill
plugin kharmanskyi/open-steps open-steps@open-steps kharmanskyi/open-steps
plugin bokuhe/claude-duet duet@duet-marketplace
plugin vercel/vercel-plugin vercel-plugin@vercel vercel/vercel-plugin
plugin databricks/databricks-agent-skills databricks@databricks-agent-skills https://github.com/databricks/databricks-agent-skills/tree/main/plugins/databricks/claude
plugin cloudflare/skills cloudflare@cloudflare cloudflare/skills
plugin aws/agent-toolkit-for-aws aws-core@agent-toolkit-for-aws https://github.com/aws/agent-toolkit-for-aws/tree/main/plugins/aws-core
plugin ayghri/i-have-adhd i-have-adhd@i-have-adhd https://github.com/ayghri/i-have-adhd/tree/main/skills/i-have-adhd
plugin zed-industries/delta-claude delta@zed-industries
plugin purposewalks9/claude-code-discord-presence discord-presence@discord-presence
plugin samyin999/busy-clawd busy-clawd@busy-clawd

ln -sfn "$CLAUDE/plugins/marketplaces/open-steps/docs/routing-block.md" "$CLAUDE/rules/dotagents/90-open-steps.md"
