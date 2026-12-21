using Falloutmon.Core;
using Xunit;

namespace Falloutmon.Core.Tests;

public class TacticalAiTests
{
    static readonly Move Bite = new("Bite", 3, 10, 1, 90);
    static readonly Func<double> Hit = () => 0.5;

    static Placement At(int x, int y, Side side, ElementType? type = null, int hp = 40, int ap = 8, IReadOnlyList<Move>? moves = null, int? spd = null) =>
        new(new Species("dummy", "Dummy", type, hp, ap, 10, 10, spd ?? (side == Side.Foe ? 9 : 5), moves ?? [Bite]), side, x, y);

    static CombatState Fight(string[] rows, params Placement[] placed) => CombatEngine.CreateBattle(rows, placed);

    static CombatState TakeTurn(CombatState state)
    {
        var n = 0;
        while (state.Winner is null && state.Active.Side == Side.Foe)
        {
            var command = TacticalAi.NextCommand(state);
            if (command is null) break;
            state = CombatEngine.Apply(state, command, Hit).State;
            if (++n > 20) throw new InvalidOperationException("AI never stops");
        }
        return state;
    }

    [Fact]
    public void WalksUpToATargetAndAttacksIt()
    {
        var state = TakeTurn(Fight(["......"], At(5, 0, Side.Foe), At(1, 0, Side.Player)));
        Assert.Equal(2, state.Units[0].X);
        Assert.Equal(30, state.Units[1].Hp); // 3 AP walking leaves one bite
    }

    [Fact]
    public void ApproachesWhenNothingIsInReach()
    {
        var state = TakeTurn(Fight(["..............."], At(14, 0, Side.Foe), At(0, 0, Side.Player)));
        Assert.Equal(6, state.Units[0].X);
    }

    [Fact]
    public void StopsWhenNoPathExists()
    {
        var state = Fight(["..T.."], At(4, 0, Side.Foe), At(0, 0, Side.Player));
        Assert.Null(TacticalAi.NextCommand(state));
    }

    [Fact]
    public void FinishesOffAWeakenedTargetRatherThanHittingAHealthyOne()
    {
        var state = Fight(["..."], At(1, 0, Side.Foe, ap: 3), At(0, 0, Side.Player), At(2, 0, Side.Player));
        state = state.ReplaceUnit(state.Units[2] with { Hp = 8 });
        state = TakeTurn(state);
        Assert.Equal([40, 40, 0], state.Units.Select(u => u.Hp).ToArray());
    }

    [Fact]
    public void PrefersTheMoveItsTargetIsWeakTo()
    {
        Move Shot(ElementType type) => new(type.ToString(), 3, 10, 1, 90, type);
        var state = TakeTurn(Fight([".."],
            At(0, 0, Side.Foe, ap: 3, moves: [Shot(ElementType.Ember), Shot(ElementType.Bloom)]),
            At(1, 0, Side.Player, ElementType.Tide)));
        Assert.Equal(25, state.Units[1].Hp);
    }

    [Fact]
    public void DoesNotStepIntoFireToAttackWhenASafeTileWorks()
    {
        var state = Fight(["....", "...."], At(3, 0, Side.Foe, ap: 8), At(0, 0, Side.Player));
        state = state.ReplaceTile(1, 0, state.TileAt(1, 0) with { Fire = 5 });
        state = TakeTurn(state);
        Assert.Equal(40, state.Units[0].Hp);
        Assert.True(state.Units[1].Hp < 40);
    }

    [Fact]
    public void DoesNotEndItsWalkInWaterWhenAnEnemyCanElectrifyIt()
    {
        var zap = new Move("Zap", 3, 10, 3, 90, ElementType.Volt);
        var state = TakeTurn(Fight(["........~~......"], At(15, 0, Side.Foe, ap: 9), At(0, 0, Side.Player, moves: [zap])));
        Assert.Equal(10, state.Units[0].X);
    }
}
