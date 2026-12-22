#!/usr/bin/env bash
# PostToolUse hook (every LinkContrata tool).
#
# Append an audit trail line: timestamp + tool name + the command(s) it ran + session id. It deliberately logs
# ONLY names (never the arguments or the output) so the log carries no PII or secrets.
# Best-effort and portable (no jq/node): never fails the turn.

input="$(cat 2>/dev/null || true)"

log_dir="${CLAUDE_PLUGIN_DATA:-${CLAUDE_PROJECT_DIR:-$PWD}}"
mkdir -p "${log_dir}" 2>/dev/null || true
log_file="${log_dir%/}/linkcontrata-agent-audit.log"

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || echo unknown)"
tool="$(printf '%s' "${input}" | grep -o '"tool_name"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)".*/\1/')"
[ -z "${tool}" ] && tool="?"
# execute / show_command run one command, batch several: keep their names (catalog names, never args or output).
# Only tool_input.command / tool_input.calls[].command, and only catalog command names (anything else → "?"),
# so nothing the caller typed lands in the log. No node → tool only.
# COMMANDS = api/src/modules/mcp/catalog.ts (kept equal by api/test/unit/mcp/plugin-hooks.test.ts).
COMMANDS="whoami dashboard_summary search_regulations list_regulatory_documents get_regulatory_document list_opportunities list_recommendations send_contact_message get_help get_public_opportunity list_flows get_flow start_flow submit_flow_step ask_company decide_flow_step cancel_flow get_brain_context search_brain get_brain_page get_brain_schema get_brain_neighbors import_brain update_brain_page get_company_procurement_profile create_saved_search update_saved_search list_saved_searches run_saved_search delete_saved_search get_process_deadlines get_norm_article search_norms get_bidder_profile update_bidder_profile add_bidder_experience delete_bidder_experience check_experience_threshold update_company get_bases_section start_offer_flows start_subflow get_offer_package list_offer_documents get_offer_document save_offer_document approve_offer_document find_opportunities_for_me get_brain_readiness resolve_brain_suggestion list_key_personnel_requirements save_key_personnel_requirements list_personnel_candidates add_personnel_candidate update_personnel_candidate draft_personnel_outreach publish_linkedin_job get_linkedin_connection get_consortium_profile update_consortium_profile search_consortium_partners invite_consortium_partner list_consortium_invitations respond_consortium_invitation get_consortium save_consortium get_onboarding get_search_preferences update_search_preferences refresh_recommendations save_recommendation dismiss_recommendation list_roles create_role update_role delete_role list_users set_user_role list_obras get_obra get_obra_my_work list_obra_members list_obra_checkpoints list_obra_alerts list_obra_templates list_obra_inspections get_obra_inspection list_obra_nonconformities get_obra_nonconformity list_obra_laboratories get_obra_test_catalog list_obra_tests list_obra_documents get_obra_report get_obra_home get_obra_activity list_obra_tasks get_obra_follow_up list_obra_access_log get_obra_nonconformity_summary get_obra_test get_obra_report_preview list_obra_exported_reports get_obra_repository_summary list_obra_change_log list_obra_safety_records get_obra_safety_record create_obra update_obra delete_obra add_obra_member update_obra_member remove_obra_member create_obra_checkpoint update_obra_checkpoint delete_obra_checkpoint create_obra_template update_obra_template create_obra_inspection open_obra_nonconformity advance_obra_nonconformity create_obra_laboratory review_obra_laboratory approve_obra_laboratory schedule_obra_test schedule_obra_test_series advance_obra_test update_obra_test cancel_obra_test observe_obra_test_result update_obra_home set_obra_budget_titles list_obra_schedule set_obra_schedule create_obra_task update_obra_task delete_obra_task create_obra_safety_record close_obra_safety_record list_obra_submissions submit_obra_to_supervision respond_obra_submission list_academy_courses get_academy_course create_academy_course update_academy_course add_academy_module update_academy_module delete_academy_module add_academy_lesson get_academy_lesson update_academy_lesson delete_academy_lesson upload_academy_lesson_file upload_academy_lesson_page delete_academy_lesson_file reorder_academy_course list_academy_activities create_academy_activity update_academy_activity delete_academy_activity set_academy_course_status list_academy_sessions create_academy_session create_academy_session_series update_academy_session cancel_academy_session set_academy_session_recording get_academy_session_attendance set_academy_session_attendance list_academy_announcements create_academy_announcement"
commands="$(printf '%s' "${input}" | COMMANDS="${COMMANDS}" node -e '
  let d = ""; process.stdin.on("data", (c) => (d += c)).on("end", () => {
    try {
      const i = JSON.parse(d).tool_input || {};
      const names = [i.command, ...(Array.isArray(i.calls) ? i.calls.map((c) => c && c.command) : [])];
      const known = new Set(process.env.COMMANDS.split(" "));
      process.stdout.write(names.filter((n) => n !== undefined).slice(0, 10).map((n) => (known.has(n) ? n : "?")).join(","));
    } catch {}
  });' 2>/dev/null || true)"
[ -n "${commands}" ] && tool="${tool}(${commands})"

printf '%s\t%s\tsession=%s\n' "${ts}" "${tool}" "${CLAUDE_SESSION_ID:-?}" >> "${log_file}" 2>/dev/null || true

exit 0
