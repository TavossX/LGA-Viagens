using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace TravelAgency.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddClientTravelAccess : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTimeOffset>(
                name: "client_access_expires_at",
                table: "travel_packages",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "client_travel_accesses",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    customer_id = table.Column<Guid>(type: "uuid", nullable: false),
                    travel_package_id = table.Column<Guid>(type: "uuid", nullable: false),
                    reservation_id = table.Column<Guid>(type: "uuid", nullable: true),
                    status = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    granted_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    revoked_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                    expires_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                    granted_by_user_id = table.Column<Guid>(type: "uuid", nullable: false),
                    customer_id1 = table.Column<Guid>(type: "uuid", nullable: true),
                    travel_package_id1 = table.Column<Guid>(type: "uuid", nullable: true),
                    user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    created_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    updated_at = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                    is_deleted = table.Column<bool>(type: "boolean", nullable: false),
                    row_version = table.Column<long>(type: "bigint", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_client_travel_accesses", x => x.id);
                    table.ForeignKey(
                        name: "fk_client_travel_accesses_customers_customer_id",
                        column: x => x.customer_id,
                        principalTable: "customers",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_client_travel_accesses_customers_customer_id1",
                        column: x => x.customer_id1,
                        principalTable: "customers",
                        principalColumn: "id");
                    table.ForeignKey(
                        name: "fk_client_travel_accesses_reservations_reservation_id",
                        column: x => x.reservation_id,
                        principalTable: "reservations",
                        principalColumn: "id");
                    table.ForeignKey(
                        name: "fk_client_travel_accesses_travel_packages_travel_package_id",
                        column: x => x.travel_package_id,
                        principalTable: "travel_packages",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_client_travel_accesses_travel_packages_travel_package_id1",
                        column: x => x.travel_package_id1,
                        principalTable: "travel_packages",
                        principalColumn: "id");
                    table.ForeignKey(
                        name: "fk_client_travel_accesses_users_granted_by_user_id",
                        column: x => x.granted_by_user_id,
                        principalTable: "users",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_client_travel_accesses_users_user_id",
                        column: x => x.user_id,
                        principalTable: "users",
                        principalColumn: "id");
                });

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_customer",
                table: "client_travel_accesses",
                column: "customer_id");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_customer_id1",
                table: "client_travel_accesses",
                column: "customer_id1");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_customer_package",
                table: "client_travel_accesses",
                columns: new[] { "customer_id", "travel_package_id" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_expires_at",
                table: "client_travel_accesses",
                column: "expires_at");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_granted_by_user_id",
                table: "client_travel_accesses",
                column: "granted_by_user_id");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_package",
                table: "client_travel_accesses",
                column: "travel_package_id");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_reservation_id",
                table: "client_travel_accesses",
                column: "reservation_id");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_status",
                table: "client_travel_accesses",
                column: "status");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_travel_package_id1",
                table: "client_travel_accesses",
                column: "travel_package_id1");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_user_id",
                table: "client_travel_accesses",
                column: "user_id");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "client_travel_accesses");

            migrationBuilder.DropColumn(
                name: "client_access_expires_at",
                table: "travel_packages");
        }
    }
}
