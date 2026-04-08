program dem
    use omp_lib
    implicit none



    ! Parameters and variables
    ! Here now we are going to use OpenMP to parallelize the code.

    integer, parameter :: N = 1000
    real(8) :: pos(3,N), vel(3,N), force(3,N)
    real(8) :: radius(N), mass(N)
    real(8) :: rij(3), nij(3), dist, delta, vn, Fn
    real(8) :: Lx, Ly, Lz, g, kn, gn, dt, t, KE
    real(8) :: t_start, t_end
    real(8) :: time_gravity, time_pp, time_wall, time_integration, total_time
    logical :: overlap
    integer :: i, j, step, nsteps

    time_gravity = 0.0d0
    time_pp = 0.0d0
    time_wall = 0.0d0
    time_integration = 0.0d0

    ! Open output files
    open(unit=10, file='profiling_results.txt', status='replace', action='write')
    open(unit=20, file='positions_1000.txt', status='replace', action='write')

    ! Box dimensions
    Lx = 3.0d0
    Ly = 3.0d0
    Lz = 3.0d0

    ! Physical parameters
    g = -9.81d0
    kn = 100000.0d0
    gn = 10.0d0

    ! Time parameters
    dt = 0.0001d0
    nsteps = 100000
    t = 0.0d0

    ! Set particle properties
    do i = 1, N
        radius(i) = 0.05d0
        mass(i) = 1.0d0
    end do

    ! Initialize positions randomly with no overlap
    call random_seed()
    do i = 1, N
        do
            call random_number(pos(1,i))
            call random_number(pos(2,i))
            call random_number(pos(3,i))
            pos(1,i) = radius(i) + pos(1,i) * (Lx - 2.0d0*radius(i))
            pos(2,i) = radius(i) + pos(2,i) * (Ly - 2.0d0*radius(i))
            pos(3,i) = radius(i) + pos(3,i) * (Lz - 2.0d0*radius(i))
            overlap = .false.
            do j = 1, i-1
                dist = sqrt((pos(1,i)-pos(1,j))**2 + &
                            (pos(2,i)-pos(2,j))**2 + &
                            (pos(3,i)-pos(3,j))**2)
                if (dist < radius(i) + radius(j)) then
                    overlap = .true.
                    exit
                end if
            end do
            if (.not. overlap) exit
        end do
    end do

    ! Zero initial velocities
    vel(:,:) = 0.0d0

    print *, 'Starting simulation with ', omp_get_max_threads(), ' threads...'

    ! Time loop
    do step = 1, nsteps

        ! Reset forces
        force(:,:) = 0.0d0
        t_start = omp_get_wtime()
        ! Add gravity
        do i = 1, N
            force(3,i) = force(3,i) + mass(i) * g
        end do
        t_end = omp_get_wtime()
        time_gravity = time_gravity + (t_end - t_start)

        ! Particle-particle contacts
        t_start = omp_get_wtime()
        !$OMP PARALLEL DO PRIVATE(i, j, rij, nij, dist, delta, vn, Fn) SHARED(pos, vel, radius, force, kn, gn)
        do i = 1, N-1
            do j = i+1, N
                rij(1) = pos(1,j) - pos(1,i)
                rij(2) = pos(2,j) - pos(2,i)
                rij(3) = pos(3,j) - pos(3,i)

                dist = sqrt(rij(1)**2 + rij(2)**2 + rij(3)**2)

                if (dist < 1.0d-14) cycle   ! skip degenerate case to avoid NaN

                delta = radius(i) + radius(j) - dist

                if (delta > 0.0d0) then
                    nij(1) = rij(1) / dist
                    nij(2) = rij(2) / dist
                    nij(3) = rij(3) / dist

                    vn = (vel(1,j)-vel(1,i))*nij(1) + &
                         (vel(2,j)-vel(2,i))*nij(2) + &
                         (vel(3,j)-vel(3,i))*nij(3)

                    Fn = kn*delta - gn*vn
                    Fn = max(0.0d0, Fn)
                    !$OMP Atomic
                    force(1,i) = force(1,i) - Fn * nij(1)
                    !$OMP Atomic
                    force(2,i) = force(2,i) - Fn * nij(2)
                    !$OMP Atomic
                    force(3,i) = force(3,i) - Fn * nij(3)
                    !$OMP Atomic
                    force(1,j) = force(1,j) + Fn * nij(1)
                    !$OMP Atomic
                    force(2,j) = force(2,j) + Fn * nij(2)
                    !$OMP Atomic
                    force(3,j) = force(3,j) + Fn * nij(3)
                end if
            end do
        end do
        !$OMP END PARALLEL DO
        t_end = omp_get_wtime()
        time_pp = time_pp + (t_end - t_start)

        ! Wall contacts
        t_start = omp_get_wtime()
        do i = 1, N
            ! Floor (z = 0)
            delta = radius(i) - pos(3,i)
            if (delta > 0.0d0) then
                Fn = kn*delta - gn*(vel(3,i))
                Fn = max(0.0d0, Fn)
                force(3,i) = force(3,i) + Fn
            end if

            ! Top wall (z = Lz)
            delta = radius(i) - (Lz - pos(3,i))
            if (delta > 0.0d0) then
                Fn = kn*delta + gn*(vel(3,i))
                Fn = max(0.0d0, Fn)
                force(3,i) = force(3,i) - Fn
            end if

            ! Left wall (x = 0)
            delta = radius(i) - pos(1,i)
            if (delta > 0.0d0) then
                Fn = kn*delta - gn*(vel(1,i))
                Fn = max(0.0d0, Fn)
                force(1,i) = force(1,i) + Fn
            end if

            ! Right wall (x = Lx)
            delta = radius(i) - (Lx - pos(1,i))
            if (delta > 0.0d0) then
                Fn = kn*delta + gn*(vel(1,i))
                Fn = max(0.0d0, Fn)
                force(1,i) = force(1,i) - Fn
            end if

            ! Front wall (y = 0)
            delta = radius(i) - pos(2,i)
            if (delta > 0.0d0) then
                Fn = kn*delta - gn*(vel(2,i))
                Fn = max(0.0d0, Fn)
                force(2,i) = force(2,i) + Fn
            end if

            ! Back wall (y = Ly)
            delta = radius(i) - (Ly - pos(2,i))
            if (delta > 0.0d0) then
                Fn = kn*delta + gn*(vel(2,i))
                Fn = max(0.0d0, Fn)
                force(2,i) = force(2,i) - Fn
            end if
        end do
        t_end = omp_get_wtime()
        time_wall = time_wall + (t_end - t_start)

        ! Integration (semi-implicit Euler)
        t_start = omp_get_wtime()
        do i = 1, N
            vel(:,i) = vel(:,i) + (force(:,i) / mass(i)) * dt
            pos(:,i) = pos(:,i) + vel(:,i) * dt
        end do
        t_end = omp_get_wtime()
        time_integration = time_integration + (t_end - t_start)

        t = t + dt

        ! Print kinetic energy every 1000 steps
        if (mod(step, 1000) == 0) then
            KE = 0.0d0
            do i = 1, N
                KE = KE + 0.5d0 * mass(i) * (vel(1,i)**2 + vel(2,i)**2 + vel(3,i)**2)
            end do
            print *, t, KE
            write(10, *) t, KE
            
            ! Save particle positions
            write(20, *) t
            do i = 1, N
                write(20, *) i, pos(1,i), pos(2,i), pos(3,i)
            end do
        end if

    end do

    total_time = time_gravity + time_pp + time_wall + time_integration
    print *, 'Total simulation time: ', total_time, ' seconds'
    ! Print total times
    print *, 'Total times:'
    print *, 'Gravity: ', time_gravity, ' seconds'
    print *, 'Particle-particle contacts: ', time_pp, ' seconds'
    print *, 'Wall contacts: ', time_wall, ' seconds'
    print *, 'Integration: ', time_integration, ' seconds'

    ! Write timing summary to output file
    write(10, *)
    write(10, *) 'Total simulation time: ', total_time, ' seconds'
    write(10, *) 'Total times:'
    write(10, *) 'Gravity: ', time_gravity, ' seconds'
    write(10, *) 'Particle-particle contacts: ', time_pp, ' seconds'
    write(10, *) 'Wall contacts: ', time_wall, ' seconds'
    write(10, *) 'Integration: ', time_integration, ' seconds'

    close(10)
    close(20)

end program dem