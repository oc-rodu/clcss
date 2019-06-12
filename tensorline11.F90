!****************************************************************************!
!  SL.f90 
!
!****************************************************************************
!
!  PROGRAM: SL
!
!  PURPOSE: Integrate shear vector fields to get shear lines
!
!  AUTHOR:	Florian Huhn
!
!  DATE:	13/10/2011
!
!****************************************************************************
!	
!	SPECIFICATION:
!
!****************************************************************************

PROGRAM FTLE

!****************************************************************************
! VARIABLES
	
	integer ::				ny, nx, ni
	integer	::				nxt, nyt

	real ::					delta_x
	integer ::				inter_t
	integer ::				tau, forw, inc
	integer :: 				t_start, t_end
	real ::					dt
	real ::					ratio
	real ::					v_scale


	character(10) ::				format_list

! GRID
	REAL, ALLOCATABLE ::			X(:,:), Y(:,:)
	
! COUNTER		
    INTEGER	 ::						l, h, o, p, rx, ry, rx1, ry1

	character(5) ::					no, nr
	CHARACTER(5) ::					num, lnum
	CHARACTER(3) ::					knum
	CHARACTER(4) ::					pnum	
	
! INITIAL CONDITIONS
	REAL, ALLOCATABLE ::			xy0(:,:)

! TRACER GRID INITIAL
	REAL, ALLOCATABLE ::			XT(:,:), YT(:,:)
! TRACER GRID FINAL
	REAL, ALLOCATABLE ::			XTf(:,:,:), YTf(:,:,:), XTf_back(:,:,:), YTf_back(:,:,:)	

! VECTOR FIELDS
	real, ALLOCATABLE ::			Fvx(:,:,:), Fvy(:,:,:)

! SHEARLINES
	REAL , ALLOCATABLE::			curve(:,:,:)

! FILE PATHS
	CHARACTER(2)		::			readpath
	CHARACTER(6)		::			writepath
	CHARACTER(40) ::				outfile

	character(75)		::			stringin

!***************************************************************************************

    
	readpath =  './'
	writepath = './'

   		
	! formats
	1  	format (e12.4)
	

! READ PARAMETER FILE


	open(1,file=readpath//'tensorline11.incl', status='old')

			read(1, *)  nx 
			write(*,*) 'nx					', nx

			read(1, *)  ny 
			write(*,*) 'ny					', ny

			read(1, *)  ni 
			write(*,*) 'ni					', ni

			read(1, *)  tau 
			write(*,*) 'tau					', tau

			read(1, *)  inter_t
			write(*,*) 'inter_t				', inter_t

			read(1, *)  delta_x
			write(*,*) 'delta_x				', delta_x

			read(1, *)  v_scale
			write(*,*) 'v_scale				', v_scale
				
			write(*,*)' '

	close(1)	


! inter steps
dt 		=               1./inter_t

!------------------------------------------------------------------------------

! START TIME COUNTER FOR PROGRAM
!	time = TIMEF()  

!------------------------------------------------------------------------------
! WRITE PARAMETER FILE

	!open(1,file=writepath//'parameter.txt', status='replace')
	open(1,file='parameter.txt', status='replace')
		write (1,*) 'ny:				', ny
		write (1,*) 'nx:				', nx
		write (1,*) 'ni:				', ni
		write (1,*) 'tau:				', tau
		write (1,*) 'inter_t:			', inter_t
		write (1,*) 'delta_x:			', delta_x
		write (1,*) 'v_scale:			', v_scale

		write (1,*) ''
		write (1,*) 'ny:				Dimension in y direction. Matrices have dimension (m x n) = (ny x nx)'
		write (1,*) 'nx:				Dimension in x direction'
		write (1,*) 'tau:				Number of integration steps'
		write (1,*) 'inter_t:			Number of intermediate integration steps that are not saved'	
		write (1,*) 'delta_x:			Grid distance'		
		write (1,*) 'v_scale:			Factor to scale the vector field'		
	close(1)

	write(*,*) ' '
	!write(*,*) 'Check parameters!'
	!write(*,*) 'Press ENTER to continue!'
	!read(*,*) 

!------------------------------------------------------------------------------
	
	ALLOCATE(X(ny,nx))
	ALLOCATE(Y(ny,nx))

	ALLOCATE(Fvx(2, ny, nx))
	ALLOCATE(Fvy(2, ny, nx))

!------------------------------------------------------------------------------

! CREATE GRIDS:

! velocity data grid
	FORALL(i=1:ny, j=1:nx) X(i,j) = j
	FORALL(i=1:ny, j=1:nx) Y(i,j) = i
	write(*,*) 'vector field dim_x: ', nx
	write(*,*) 'vector field dim_y: ', ny

! tracer particle grid XT, YT	
	nxt = 1
	nyt = ni
	write(*,*) 'Length of list of initial conditions:	', ni

! Initial conditions
	ALLOCATE(xy0(ni,2))					! list with initial positions loaded from file
	ALLOCATE(XT(ni,1))					! X list with initial positions
	ALLOCATE(YT(ni,1))					! Y list with initial positions

!********************************************
! load initial conditions xy0 (double column x,y) from ascii files
			
	write(*,*) 'Load initial conditions...'

	open(1,file = readpath//'xy0.txt', status='old')
		read (1,*) ((xy0(i,j), j=1,2), i=1,ni)
	close(1)

	write(*,*) '...done!'
!********************************************
! separate to X and Y
	FORALL(i=1:ni) XT(i,1) = xy0(i,1)		
	FORALL(i=1:ni) YT(i,1) = xy0(i,2)		

	!CALL array2file(writepath//'XT.txt', XT, nxt, nyt)
	CALL array2file('XT.txt', XT, nxt, nyt)
	!CALL array2file(writepath//'YT.txt', YT, nxt, nyt)
	CALL array2file('YT.txt', YT, nxt, nyt)

	ALLOCATE(XTf (3, nyt, nxt))			! tracer particle tajectories
	ALLOCATE(YTf (3, nyt, nxt))
	ALLOCATE(XTf_back (3, nyt, nxt))
	ALLOCATE(YTf_back (3, nyt, nxt))

	ALLOCATE(curve (ni, 2*tau, 2))

!********************************************
! initialize tracer positions
				XTf(1,:,:) = XT
				YTf(1,:,:) = YT
				XTf(2,:,:) = XT
				YTf(2,:,:) = YT
				XTf_back(1,:,:) = XT
				YTf_back(1,:,:) = YT
				XTf_back(2,:,:) = XT
				YTf_back(2,:,:) = YT

!********************************************
! load eigenvector field from ascii files			

! + v plus
	open(1,file = readpath//'vx.txt', status='old')
		read (1,*) ((Fvx(1,i,j), j=1,nx), i=1,ny)
	close(1)
	open(1,file = readpath//'vy.txt', status='old')
		read (1,*) ((Fvy(1,i,j), j=1,nx), i=1,ny)
	close(1)

! - v plus
		Fvx(2,:,:) = - Fvx(1,:,:)
		Fvy(2,:,:) = - Fvy(1,:,:)


!*************************************************************************************************
!MAIN
				
			DO k = 1, tau						! loop for integrating the vector field
						
				!write(knum,'(i0.3)') k
				IF (mod(k,tau/10).EQ.0) THEN
					write(*,*)	'progress:			', real(k)/real(tau)*100, '%'
!					write(*,*)	'tau:			', k
				ENDIF

				DO o = 1,inter_t			! loop over inter steps that are not saved									

					! 4th order Runge-Kutta integration with linear interpolation
						! fwd
						CALL RuKu_local_interp(X, Y, ny, nx, Fvx(1,:,:), Fvx(1,:,:), Fvy(1,:,:), Fvy(1,:,:), nyt, nxt, XTf(1,:,:), YTf(1,:,:), XTf(2,:,:), YTf(2,:,:), v_scale, dt, XTf(3,:,:), YTf(3,:,:))						
						XTf(1,:,:) = XTf(2,:,:)
						XTf(2,:,:) = XTf(3,:,:)
						YTf(1,:,:) = YTf(2,:,:)
						YTf(2,:,:) = YTf(3,:,:)

						! bwd
						CALL RuKu_local_interp(X, Y, ny, nx, Fvx(2,:,:), Fvx(2,:,:), Fvy(2,:,:), Fvy(2,:,:), nyt, nxt, XTf_back(1,:,:), YTf_back(1,:,:), XTf_back(2,:,:), YTf_back(2,:,:), v_scale, dt, XTf_back(3,:,:), YTf_back(3,:,:))						
						XTf_back(1,:,:) = XTf_back(2,:,:)
						XTf_back(2,:,:) = XTf_back(3,:,:)
						YTf_back(1,:,:) = YTf_back(2,:,:)
						YTf_back(2,:,:) = YTf_back(3,:,:)						

				ENDDO	


				! DEFINE SHEARLINES SL
				!SL (#trajectory, time, x/y)
				! fwd
				FORALL(i=1:ni) curve(i,tau+k,1) = XTf(3,i,1)
				FORALL(i=1:ni) curve(i,tau+k,2) = YTf(3,i,1)
				! bwd
				FORALL(i=1:ni) curve(i,tau-k+1,1) = XTf_back(3,i,1)
				FORALL(i=1:ni) curve(i,tau-k+1,2) = YTf_back(3,i,1)				

			ENDDO								
			
			
			
! SAVE SINGLE SHEAR LINES														
DO i = 1, ni
	write(num,'(i0.5)') i
	!CALL array2file(writepath//'curve_'//num//'.txt', curve(i,:,:), 2, 2*tau)
	CALL array2file('curve_'//num//'.txt', curve(i,:,:), 2, 2*tau)

ENDDO

!------------------------------------------------------------------------------

	 
print *, 'Anda muy bien...!'
!time = TIMEF()
!write(*,*) 'Total time [min]: ', time/60.

!read  (*,*) 


END PROGRAM FTLE


! END OF MAIN PROGRAM
!**********************************************************************************************






!**********************************************************************************************
! SUBROUTINES
! 
! INDEX
!*****************************************
! 1		array2file
!*****************************************
! 2		RuKu_local_interp
!*****************************************
! 3		interp_bilin
!*****************************************
! 4		ROUND
!*****************************************



!*****************************************
! 1 
!*****************************************
! array2file
! write array with 2 dimension (nxt, nyt) to ascii file
subroutine array2file(filename, array, nxt, nyt) 

	implicit none
	CHARACTER ::		filename*(*) 
	CHARACTER(100) ::	format_list
	integer, intent(in) :: nxt, nyt
	integer :: i, j
	real :: array(nyt, nxt), array_flip(nxt, nyt)

	format_list = '('//'    '//'e12.4)'					! 3 spaces for three digit dimension, there is still a problem for large matrices with 4-digits dimensions
	write(format_list(2:5),'(i4)') nxt
	!write(*,*) format_list

	FORALL(i=1:nyt, j=1:nxt) array_flip(j,i) = array(i,j)					! transpose

	open(1,file=filename, status='replace')
			write (unit=1,fmt=format_list) array_flip
	close(1)
!	write(*,*) '...saved!'

end subroutine


!*****************************************
! 2
!*****************************************
! RuKu_local_interp
! make one 4th order Runge-Kutta integration of the tracer positions X1,Y1 to tracer positions X2,Y2
! introduce a local correction of the vector field, so discontinuities are avoided

subroutine RuKu_local_interp(X, Y, m, n, VX1, VX3, VY1, VY3, mp, np, X0, Y0, X1, Y1, v_scale, dt, X2, Y2)
	
! IN
	implicit none
	integer ::		m, n, mp, np
	real ::			VX1(m,n), VY1(m,n), VX3(m,n), VY3(m,n)
	real ::			X(m,n), Y(m,n)
	real ::			X0(mp,np), Y0(mp,np)	! position one step before
	real ::			X1(mp,np), Y1(mp,np)	! current position
	real ::			dt, v_scale

!LOCAL

	integer ::		i,j, k, l
	real ::			k1x(1,1), k2x(1,1), k3x(1,1), k4x(1,1), k1y(1,1), k2y(1,1), k3y(1,1), k4y(1,1)
	real ::			XL(3,3), YL(3,3)
	real ::			VXL(3,3), VYL(3,3)
	integer ::		ip, jp		! rounded positions

! OUT
	real ::			X2(mp,np), Y2(mp,np)	! next position

!-----------------------------------

! loop over initial conditions (tracers)
DO i=1,mp
DO j=1,1

	! closest point to tracer
	CALL ROUND(X1(i,j), jp)
	CALL ROUND(Y1(i,j), ip)
!	write(*,*) 'X1, Y1  ', X1(i,j), Y1(i,j)
!	write(*,*) 'jp, ip  ', jp, ip

	IF ( jp>=X(1,n) .OR. ip>=Y(m,1) .OR. jp<=X(1,1) .OR. ip<=Y(1,1) ) THEN
!		write(*,*) X(1,1), Y(1,1), X(1,n), Y(m,1)
!		write(*,*) 'ip, jp over boundary. Set to zero! '		
		X2(i,j) = 0
		Y2(i,j) = 0

	ELSE

		! local 3x3 grid around point that is closest to tracer
		FORALL(k=1:3, l=1:3) XL(k,l) = l 
		FORALL(k=1:3, l=1:3) YL(k,l) = k 
	
		! local 3x3 velocity field around point that is closest to tracer
		FORALL(k=-1:+1:1, l=-1:+1:1) VXL(k+2,l+2) = VX1(k+ip, l+jp)
		FORALL(k=-1:+1:1, l=-1:+1:1) VYL(k+2,l+2) = VY1(k+ip, l+jp)
		
		! correct orientation of local vector field such that trajectory is smooth, 
		! i.e. all vectors point in the same orientation as the movement step of the tracer before
		DO k=-1,1
		DO l=-1,1
			! check scalar product of last step and all 9 vectors in local vector field and switch orientation if result is negative
			! orientate all vectors in local vector field along last tracer step direction
			IF (   ((X1(i,j)-X0(i,j))*VXL(k+2,l+2) + (Y1(i,j)-Y0(i,j))*VYL(k+2,l+2) )   .LT.  0.  ) THEN
				VXL(k+2,l+2) =  - VXL(k+2,l+2)
				VYL(k+2,l+2) =  - VYL(k+2,l+2)
			ENDIF
		ENDDO
		ENDDO
		
		! get scalar values k1, k2, k3, k4 for RK4 advection of tracer (i,j)
		CALL interp_bilin(XL, YL, VXL*v_scale, 3, 3, 2+ X1(i,j)-jp, 2+ Y1(i,j)-ip , 1, 1, k1x(1,1))
		CALL interp_bilin(XL, YL, VYL*v_scale, 3, 3, 2+ X1(i,j)-jp, 2+ Y1(i,j)-ip , 1, 1, k1y(1,1))
	
		CALL interp_bilin(XL, YL, VXL*v_scale, 3, 3, 2+ X1(i,j)-jp +0.5*k1x*dt, 2+ Y1(i,j)-ip +0.5*k1y*dt, 1, 1, k2x(1,1))
		CALL interp_bilin(XL, YL, VYL*v_scale, 3, 3, 2+ X1(i,j)-jp +0.5*k1x*dt, 2+ Y1(i,j)-ip +0.5*k1y*dt, 1, 1, k2y(1,1))
	
		CALL interp_bilin(XL, YL, VXL*v_scale, 3, 3, 2+ X1(i,j)-jp +0.5*k2x*dt, 2+ Y1(i,j)-ip +0.5*k2y*dt, 1, 1, k3x(1,1))
		CALL interp_bilin(XL, YL, VYL*v_scale, 3, 3, 2+ X1(i,j)-jp +0.5*k2x*dt, 2+ Y1(i,j)-ip +0.5*k2y*dt, 1, 1, k3y(1,1))
	
		CALL interp_bilin(XL, YL, VXL*v_scale, 3, 3, 2+ X1(i,j)-jp +k3x*dt, 2+ Y1(i,j)-ip +k3y*dt, 1, 1, k4x(1,1))
		CALL interp_bilin(XL, YL, VYL*v_scale, 3, 3, 2+ X1(i,j)-jp +k3x*dt, 2+ Y1(i,j)-ip +k3y*dt, 1, 1, k4y(1,1))
	
		! RK4 Advection step
		X2(i,j) = X1(i,j) + 1/6.*(k1x(1,1) + k2x(1,1) + k3x(1,1) + k4x(1,1)) *dt
		Y2(i,j) = Y1(i,j) + 1/6.*(k1y(1,1) + k2y(1,1) + k3y(1,1) + k4y(1,1)) *dt
		
	
	ENDIF
	

ENDDO
ENDDO
		

end subroutine RuKu_local_interp



!*****************************************
! 3
!*****************************************
! interp_bilin
! interpolate the function Z, defined on (m x n)-grid (X,Y) with linear interpolation to (mp x np)-grid (Xp,Yp)
! the resulting fucntion on the (mp x np)-grid (Xp,Yp) is Zp

subroutine interp_bilin(X, Y, Z, m, n, Xp, Yp, mp, np, Zp)
	
! IN
	implicit none
	integer ::		m, n, mp, np
	real ::			X(m,n), Y(m,n), Z(m,n), Xp(mp,np), Yp(mp,np)
!LOCAL
	real ::			dxZ(m,n), dyZ(m,n), dxdyZ(m,n), c(4,4)
	real ::			y1, y2, y3, y4
	integer ::		i,j, k, l
	integer ::		ic, jc					! indices for coefficient matrix
	real ::			t,u, d1, d2
! OUT
	real ::			Zp(mp,np)

!-----------------------------------

	d1 = X(1,2) - X(1,1);		! grid size in x direction
	d2 = Y(2,1) - Y(1,1);		! grid size in y direction

! define the right pixel for a evaluation point
	DO i=1,mp
		DO j=1,np
			
			IF (ISNAN(Xp(i,j)) .OR. ISNAN(Yp(i,j))) THEN
				write(*,*) 'Xp: ', Xp(i,j)
				write(*,*) 'Yp: ', Yp(i,j)
			ENDIF

			ic = FLOOR(Yp(i,j) )			
			jc = FLOOR(Xp(i,j) )			!!!!!!!! the grid size has to be 1 for this method!!!!!!!!!!

!			write(*,*) 'interlin ic', ic
!			write(*,*) 'interlin jc', jc

			t = Xp(i,j)  - jc 
			u = Yp(i,j)  - ic 
!			write(*,*) 't', t
!			write(*,*) 'u', u

		!!!!!! set velocity field == 0 for points outside of velocity data grid (i=1:m, j=1:n)
!			IF( jc>=X(1,n) .OR. ic>=Y(m,1) .OR. jc<=X(1,1) .OR. ic<=Y(1,1) ) THEN		! tracer outside of velocity data field		
!				Zp(i,j) = 0.
!			ELSE
				y1 = Z(ic,jc)
				y2 = Z(ic,jc+1)
				y3 = Z(ic+1,jc+1)
				y4 = Z(ic+1,jc)
				
				Zp(i,j)	= (1-t)*(1-u)*y1 + t*(1-u)*y2 + t*u*y3 + (1-t)*u*y4		! linear interpolation		
!			ENDIF

!			write(*,*) 'y1 y2 y3 y4', y1, y2, y3, y4
!			write(*,*) 'interp value Zp', Zp

		ENDDO
	ENDDO

end subroutine interp_bilin




!*****************************************
! 4
!*****************************************
! round a real variable to the nearest integer
SUBROUTINE ROUND(in, out)

	implicit none
	real ::		in
	integer ::	out

	IF ( (in - FLOOR(in)) < (CEILING(in) - in) ) THEN
		out = FLOOR(in)
	ELSE
		out = CEILING(in)
	ENDIF

END SUBROUTINE ROUND




! END OF SUBROUTINES SECTION
!**********************************************************************************************