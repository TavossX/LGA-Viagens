using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace TravelAgency.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class RemoveDuplicateClientTravelAccessFks : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "fk_client_travel_accesses_customers_customer_id1",
                table: "client_travel_accesses");

            migrationBuilder.DropForeignKey(
                name: "fk_client_travel_accesses_reservations_reservation_id",
                table: "client_travel_accesses");

            migrationBuilder.DropForeignKey(
                name: "fk_client_travel_accesses_travel_packages_travel_package_id1",
                table: "client_travel_accesses");

            migrationBuilder.DropForeignKey(
                name: "fk_client_travel_accesses_users_user_id",
                table: "client_travel_accesses");

            migrationBuilder.DropIndex(
                name: "ix_client_travel_accesses_customer_id1",
                table: "client_travel_accesses");

            migrationBuilder.DropIndex(
                name: "ix_client_travel_accesses_travel_package_id1",
                table: "client_travel_accesses");

            migrationBuilder.DropIndex(
                name: "ix_client_travel_accesses_user_id",
                table: "client_travel_accesses");

            migrationBuilder.DropColumn(
                name: "customer_id1",
                table: "client_travel_accesses");

            migrationBuilder.DropColumn(
                name: "travel_package_id1",
                table: "client_travel_accesses");

            migrationBuilder.DropColumn(
                name: "user_id",
                table: "client_travel_accesses");

            migrationBuilder.AddForeignKey(
                name: "fk_client_travel_accesses_reservations_reservation_id",
                table: "client_travel_accesses",
                column: "reservation_id",
                principalTable: "reservations",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "fk_client_travel_accesses_reservations_reservation_id",
                table: "client_travel_accesses");

            migrationBuilder.AddColumn<Guid>(
                name: "customer_id1",
                table: "client_travel_accesses",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "travel_package_id1",
                table: "client_travel_accesses",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "user_id",
                table: "client_travel_accesses",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_customer_id1",
                table: "client_travel_accesses",
                column: "customer_id1");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_travel_package_id1",
                table: "client_travel_accesses",
                column: "travel_package_id1");

            migrationBuilder.CreateIndex(
                name: "ix_client_travel_accesses_user_id",
                table: "client_travel_accesses",
                column: "user_id");

            migrationBuilder.AddForeignKey(
                name: "fk_client_travel_accesses_customers_customer_id1",
                table: "client_travel_accesses",
                column: "customer_id1",
                principalTable: "customers",
                principalColumn: "id");

            migrationBuilder.AddForeignKey(
                name: "fk_client_travel_accesses_reservations_reservation_id",
                table: "client_travel_accesses",
                column: "reservation_id",
                principalTable: "reservations",
                principalColumn: "id");

            migrationBuilder.AddForeignKey(
                name: "fk_client_travel_accesses_travel_packages_travel_package_id1",
                table: "client_travel_accesses",
                column: "travel_package_id1",
                principalTable: "travel_packages",
                principalColumn: "id");

            migrationBuilder.AddForeignKey(
                name: "fk_client_travel_accesses_users_user_id",
                table: "client_travel_accesses",
                column: "user_id",
                principalTable: "users",
                principalColumn: "id");
        }
    }
}
