using Domain;
using Microsoft.EntityFrameworkCore;

namespace Infrastructure;

public class FriendPlansDbContext(DbContextOptions<FriendPlansDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<WeeklyScheduleRow> WeeklySchedules => Set<WeeklyScheduleRow>();
    public DbSet<ScheduleExceptionRow> ScheduleExceptions => Set<ScheduleExceptionRow>();
    public DbSet<Group> Groups => Set<Group>();
    public DbSet<Membership> Memberships => Set<Membership>();
    public DbSet<Invite> Invites => Set<Invite>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<User>(user =>
        {
            user.HasIndex(u => u.GoogleSub).IsUnique();
        });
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
        modelBuilder.Entity<Membership>(Membership =>
        {
            Membership.HasKey(m => new { m.UserId, m.GroupId });
            Membership.HasOne<User>().WithMany()
                .HasForeignKey(m => m.UserId);
            Membership.HasOne<Group>().WithMany()
                .HasForeignKey(m => m.GroupId);
        });
        modelBuilder.Entity<Invite>(Invite =>
        {
            Invite.HasKey(i => i.Token);
            Invite.HasOne<Group>().WithMany().HasForeignKey(i => i.GroupId);
        });
    }
}