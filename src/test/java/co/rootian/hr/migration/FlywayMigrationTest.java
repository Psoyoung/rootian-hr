package co.rootian.hr.migration;

import org.flywaydb.core.Flyway;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
class FlywayMigrationTest {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:15-alpine");

    @BeforeAll
    static void migrate() {
        Flyway.configure()
                .dataSource(postgres.getJdbcUrl(), postgres.getUsername(), postgres.getPassword())
                .locations("classpath:db/migration")
                .load()
                .migrate();
    }

    @Test
    void v1_allTablesExist() throws Exception {
        List<String> expected = List.of(
                "mst_department", "mst_role", "mst_user", "dat_user_session",
                "mst_company", "mst_work_setting", "mst_leave_type", "mst_bonus_leave",
                "dat_leave_status", "his_leave_status", "dat_leave_request",
                "dat_notice", "dat_notification", "mst_document_type",
                "dat_employee_document", "mst_menu", "map_role_menu"
        );

        try (Connection conn = connection(); Statement stmt = conn.createStatement()) {
            List<String> actual = new ArrayList<>();
            ResultSet rs = stmt.executeQuery(
                    "SELECT table_name FROM information_schema.tables " +
                    "WHERE table_schema = 'public' AND table_type = 'BASE TABLE' " +
                    "  AND table_name != 'flyway_schema_history' " +
                    "ORDER BY table_name");
            while (rs.next()) {
                actual.add(rs.getString(1));
            }
            assertThat(actual).containsAll(expected);
            assertThat(actual).hasSize(expected.size());
        }
    }

    @Test
    void v2_rolesSeedData() throws Exception {
        assertThat(count("mst_role")).isEqualTo(3);
    }

    @Test
    void v2_menusSeedData() throws Exception {
        assertThat(count("mst_menu")).isEqualTo(13);
    }

    @Test
    void v2_roleMenuMappings() throws Exception {
        assertThat(count("map_role_menu")).isEqualTo(28);
    }

    @Test
    void v2_leaveTypesSeedData() throws Exception {
        assertThat(count("mst_leave_type")).isEqualTo(7);
    }

    @Test
    void v2_documentTypesSeedData() throws Exception {
        assertThat(count("mst_document_type")).isEqualTo(4);
    }

    @Test
    void v2_workSettingSeedData() throws Exception {
        assertThat(count("mst_work_setting")).isEqualTo(1);
    }

    @Test
    void v2_bonusLeaveSeedData() throws Exception {
        assertThat(count("mst_bonus_leave")).isEqualTo(3);
    }

    @Test
    void flyway_migrationsSucceeded() throws Exception {
        try (Connection conn = connection(); Statement stmt = conn.createStatement()) {
            ResultSet rs = stmt.executeQuery(
                    "SELECT version, success FROM flyway_schema_history ORDER BY installed_rank");
            List<String> versions = new ArrayList<>();
            while (rs.next()) {
                assertThat(rs.getBoolean("success")).isTrue();
                versions.add(rs.getString("version"));
            }
            assertThat(versions).containsExactly("1", "2");
        }
    }

    private Connection connection() throws Exception {
        return DriverManager.getConnection(
                postgres.getJdbcUrl(), postgres.getUsername(), postgres.getPassword());
    }

    private long count(String table) throws Exception {
        try (Connection conn = connection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM " + table)) {
            rs.next();
            return rs.getLong(1);
        }
    }
}
