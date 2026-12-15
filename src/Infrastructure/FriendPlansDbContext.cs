using Domain;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure;

public class FriendPlansDbContext(DbContextOptions<FriendPlansDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<WeeklyScheduleRow> WeeklySchedules => Set<WeeklyScheduleRow>();
    public DbSet<ScheduleExceptionRow> ScheduleExceptions => Set<ScheduleExceptionRow>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<WeeklyScheduleRow>(WeeklySchedules =>
        {
            WeeklySchedules.HasKey(s => s.UserId);
            WeeklySchedules.HasOne<User>().WithOne()
                .HasForeignKey<WeeklyScheduleRow>(s => s.UserId);
        });
        modelBuilder.Entity<ScheduleExceptionRow>(ScheduleException =>
        {
            ScheduleException.HasKey(s => new { s.UserId, s.Date });
            ScheduleException.HasOne<User>().WithMany()
                .HasForeignKey(s => s.UserId);
        });
    }
}