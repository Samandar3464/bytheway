package uz.bytheway.shared.web;

import java.util.List;
import uz.bytheway.shared.RecentDays.Day;

/** Eng eski kun birinchi, bugun oxirgi. */
public record DailyResponse(List<Day> days) {}
