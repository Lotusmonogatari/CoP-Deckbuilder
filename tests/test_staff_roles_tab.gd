extends GutTest
## The Staff Roles tab (2026-12-18) names what each role does beyond the other tabs, so no role name is typed in the code.


func test_every_staff_role_has_a_row() -> void:
	for role: String in Ledger.staff_roles(DataDB.staff):
		var found := false
		for row: Dictionary in DataDB.staff_roles:
			if str(row.get("role", "")) == role:
				found = true
		assert_true(found, "%s has a Staff Roles row" % role)


func test_each_job_is_held_by_one_named_role() -> void:
	for job: String in [DataDB.JOB_BRIEFS, DataDB.JOB_BLUNDERS]:
		var holders := 0
		for row: Dictionary in DataDB.staff_roles:
			if str(row.get(job, "")) == "Y":
				holders += 1
		assert_lte(holders, 1, "%s is held by at most one role" % job)
		assert_eq(DataDB.staff_role_for(job).is_empty(), holders == 0)


func test_the_moved_line_follows_the_tab() -> void:
	for row: Dictionary in DataDB.staff_roles:
		var expected := "" if row.get("moved_line") == null else str(row.get("moved_line"))
		assert_eq(DataDB.staff_role_moved_line(str(row.get("role", ""))), expected)
	assert_eq(DataDB.staff_role_moved_line("No Such Role"), "")


func test_the_blunder_handler_is_the_role_the_tab_names() -> void:
	var role := DataDB.staff_role_for(DataDB.JOB_BLUNDERS)
	var has_staff := DataDB.staff.any(func(staff_row: Dictionary) -> bool: return str(staff_row.get("role", "")) == role)
	assert_true(role.is_empty() or has_staff, "a named blunder role has staff to hire")
