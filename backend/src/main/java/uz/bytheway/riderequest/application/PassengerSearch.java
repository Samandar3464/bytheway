package uz.bytheway.riderequest.application;

import java.util.List;
import uz.bytheway.riderequest.DriverRoute;
import uz.bytheway.riderequest.PassengerCandidate;

/** Yo'lovchi e'lonlari bo'yicha geografik qidiruv. */
public interface PassengerSearch {

    List<PassengerCandidate> findAlong(DriverRoute driver, int limit);
}
