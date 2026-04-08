program constant_velocity
    implicit none

    real(8) :: z, vz, g, dt, t, z_exact
    integer :: n, nsteps

    z = 1.0d0
    vz = -2.0d0
    g = 0.0d0
    dt = 0.001d0
    nsteps = 500
    t = 0.0d0

    open(unit=10, file="constvel_trajectory.dat", status="replace")

    do n = 1, nsteps
        z = z + vz*dt
        t = t + dt
        z_exact = 1.0d0 + vz*t
        write(10,*) t, z, z_exact, abs(z-z_exact)
        print *, t, z,z_exact,abs(z-z_exact)
    end do

    close(10)

end program constant_velocity

