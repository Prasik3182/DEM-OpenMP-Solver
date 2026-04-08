program free_fall
    implicit none

    real(8) :: z, vz, g, dt, t, z_exact,dt_vals(7)
    integer :: n, nsteps,k

    z = 1.0d0
    vz = 0.0d0
    g = -9.81d0
    dt = 0.001d0
    nsteps = 500
    t = 0.0d0
 
 

    dt_vals = [0.1d0, 0.05d0, 0.01d0, 0.005d0, 0.001d0, 0.0005d0, 0.0001d0]

    ! Open the file before starting the loop
    open(unit=10, file="freefall_trajectory.dat", status="replace")

    do n = 1, nsteps
        vz = vz + g*dt
        z = z + vz*dt
        t = t + dt

        z_exact = 1.0d0 - 0.5d0 * 9.81d0 * t*t
        print *, t, z,z_exact,abs(z-z_exact)
        write(10,*) t, z, z_exact, abs(z-z_exact)
    end do

    ! Closing the file
    close(10)

    ! Convergence study


    open(unit=11, file='freefall_convergence.dat', status='replace')

    do k = 1, 7
        dt = dt_vals(k)
        nsteps = nint(0.3d0 / dt)   ! always run to t=0.3s
        z = 1.0d0
        vz = 0.0d0
        t = 0.0d0

        do n = 1, nsteps
            vz = vz + g * dt
            z  = z  + vz * dt
            t  = t  + dt
        end do

        z_exact = 1.0d0 - 0.5d0 * 9.81d0 * t * t
        write(11, *) dt, abs(z - z_exact)
    end do

    close(11)

end program free_fall

