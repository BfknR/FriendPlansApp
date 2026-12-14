using Domain;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure;

public class FriendPlansDbContext(DbContextOptions<FriendPlansDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<WeeklyScheduleRow> WeeklySchedules => Set<WeeklyScheduleRow>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<WeeklyScheduleRow>(WeeklySchedules =>
        {
            WeeklySchedules.HasKey(s => s.UserId);
            WeeklySchedules.HasOne<User>().WithOne()
                .HasForeignKey<WeeklyScheduleRow>(s => s.UserId);
        });
    }
}