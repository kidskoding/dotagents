#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

skills() { bunx skills add "$1" -g -y -a "${AGENTS[@]}" -s "${@:2}"; }

skills mattpocock/skills ask-matt chief-of-staff claude-handoff code-review codebase-design diagnosing-bugs domain-modeling git-guardrails-claude-code grill-me grill-with-docs grilling handoff implement implement-spec improve-codebase-architecture loop-me migrate-to-shoehorn pr prototype research retro scaffold-exercises setup-matt-pocock-skills setup-pre-commit setup-ts-deep-modules software-factory tdd teach to-questionnaire to-spec to-tickets triage wait-what wayfinder wizard writing-beats writing-for-agents writing-fragments writing-shape
skills firecrawl/firecrawl-claude-plugin brand-identity business-contact-research coupon-codes design enrich-lead fantasy-sports find-leads firecrawl firecrawl-deep-research flights-and-hotels job-postings local-businesses markets-and-filings news-coverage prices-and-plans property-listings read-docs read-literature video-transcripts
skills coreyhaines31/marketingskills '*'
skills kepano/obsidian-skills obsidian-markdown obsidian-bases obsidian-cli json-canvas defuddle
skills vercel-labs/skills find-skills
skills lanej/dotfiles presenterm
skills ckorhonen/claude-skills tui-designer
skills ChanMeng666/typst-claude-skill chanmeng-typst
skills Graphify-Labs/graphify graphify
skills Leonxlnx/taste-skill design-taste-frontend
skills pbakaus/impeccable impeccable
skills blader/humanizer humanizer
skills emilkowalski/skills apple-design
skills lemomo-ai/lemo-opuscar lemo-opuscar
skills ZeroPointRepo/youtube-skills youtube-full
skills erkamyaman/rust-anything rust-anything
skills remotion-dev/skills '*'

skills Nutlope/hallmark hallmark
skills cloudflare/security-audit-skill security-audit
skills "$REPO" '*'
for d in "$REPO"/skills/*/; do
  n=$(basename "$d")
  rm -rf "$HOME/.agents/skills/$n"
  ln -s "$REPO/skills/$n" "$HOME/.agents/skills/$n"
done
