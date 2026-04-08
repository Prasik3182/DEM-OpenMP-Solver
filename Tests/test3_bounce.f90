program bounce
    implicit none

    real(8) :: z, vz, g, dt, t
    real(8) :: R, m, kn, gn
    real(8) :: Fz, delta, Fn
    integer :: n, nsteps

    ! Particle properties
    R = 0.05d0
    m = 1.0d0

    ! Physical parameters
    g = -9.81d0
    kn = 100000.0d0

    ! Time parameters
    dt = 0.0001d0
    nsteps = 20000
    ! ------ Run 1: No damping ------
    gn = 0.0d0
    ! Initial conditions
    z = 1.0d0
    vz = 0.0d0
    t = 0.0d0

    open(unit=10, file='bounce_no_damping.txt', status='replace')
    do n = 1, nsteps
        ! Reset Force 
        Fz = 0.0d0
        ! Gravity 
        Fz = Fz + m*g
        ! Wall contact
        delta = R - z
        if (delta > 0.0d0) then
            Fn = kn * delta - gn*vz
            Fn = max(0.0d0,Fn)
            Fz = Fz + Fn
        end if
        !Semi-implicit Euler
        vz = vz + (Fz/m)*dt
        z = z + vz*dt
        t = t + dt
        !Print every 100 steps
        if (mod(n,100)==0) then
            print *, t, z
            write(10,*) t, z
        end if 

    end do
    close(10)

    ! ------ Run 2: With damping ------
    gn = 10.0d0
    ! Initial conditions
    z = 1.0d0
    vz = 0.0d0
    t = 0.0d0
    open(unit=11, file='bounce_with_damping.txt', status='replace')
    do n = 1, nsteps
        ! Reset Force 
        Fz = 0.0d0
        ! Gravity 
        Fz = Fz + m*g
        ! Wall contact
        delta = R - z
        if (delta > 0.0d0) then
            Fn = kn * delta - gn*vz
            Fn = max(0.0d0,Fn)
            Fz = Fz + Fn
        end if
        !Semi-implicit Euler
        vz = vz + (Fz/m)*dt
        z = z + vz*dt
        t = t + dt
        !Print every 100 steps
        if (mod(n,100)==0) then
            print *, t, z
            write(11,*) t, z
        end if 

    end do
    close(11)

end program bounce

