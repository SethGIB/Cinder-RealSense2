if( NOT TARGET stereolabs_zed_cinderblock )
	get_filename_component( STEREOLABS_ZED_SOURCE_PATH "${CMAKE_CURRENT_LIST_DIR}/../../src" ABSOLUTE )
	get_filename_component( STEREOLABS_ZED_INCLUDE_PATH "${CMAKE_CURRENT_LIST_DIR}/../../include" ABSOLUTE )
	get_filename_component( CINDER_PATH "${CMAKE_CURRENT_LIST_DIR}/../../../.." ABSOLUTE )

	# Find ZED SDK
	if(NOT ZED_FOUND)
		# Set up search paths for ZED SDK
		if(WIN32)
			set(ZED_SDK_HINTS
				"C:/Program Files (x86)/ZED SDK"
				"C:/Program Files/ZED SDK"
			)
		elseif(UNIX)
			set(ZED_SDK_HINTS
				"/usr/local/zed"
			)
		endif()

		# Try to find ZED SDK using its config file
		find_package(ZED 4.0 CONFIG QUIET HINTS ${ZED_SDK_HINTS})

		if(NOT ZED_FOUND)
			# Fallback: try environment variable
			if(DEFINED ENV{ZED_SDK_ROOT_DIR})
				find_package(ZED 4.0 CONFIG QUIET HINTS $ENV{ZED_SDK_ROOT_DIR})
			endif()
		endif()

		if(ZED_FOUND)
			message(STATUS "ZED SDK found at ${ZED_INCLUDE_DIRS}")
		else()
			message(WARNING "ZED SDK not found. Please install ZED SDK 4.0+ or set ZED_SDK_ROOT_DIR")
		endif()
	endif()

	# Find CUDA (required by ZED SDK)
	if(ZED_FOUND AND NOT CUDA_FOUND AND NOT CUDAToolkit_FOUND)
		find_package(CUDA ${ZED_CUDA_VERSION} QUIET)
		if(NOT CUDA_FOUND)
			# Try modern CMake CUDA support
			find_package(CUDAToolkit ${ZED_CUDA_VERSION} QUIET)
		endif()

		if(CUDA_FOUND)
			message(STATUS "CUDA found: ${CUDA_VERSION}")
		elseif(CUDAToolkit_FOUND)
			message(STATUS "CUDA Toolkit found: ${CUDAToolkit_VERSION}")
		endif()
	endif()

	# Create the block library target
	add_library( stereolabs_zed_cinderblock
		${STEREOLABS_ZED_SOURCE_PATH}/StereolabsZed.cpp
		${STEREOLABS_ZED_SOURCE_PATH}/StereolabsZedGl.cpp
	)

	# Add include directories
	target_include_directories( stereolabs_zed_cinderblock PUBLIC "${STEREOLABS_ZED_INCLUDE_PATH}" )
	target_include_directories( stereolabs_zed_cinderblock SYSTEM BEFORE PUBLIC "${CINDER_PATH}/include" )

	# Add ZED SDK includes and libraries if found
	if(ZED_FOUND)
		target_include_directories( stereolabs_zed_cinderblock PUBLIC ${ZED_INCLUDE_DIRS} )
		target_link_libraries( stereolabs_zed_cinderblock PUBLIC ${ZED_LIBRARIES} )

		# Add ZED library directory
		if(ZED_LIBRARY_DIR)
			link_directories(${ZED_LIBRARY_DIR})
		endif()
	endif()

	# Add CUDA includes and libraries if found
	if(CUDA_FOUND)
		target_include_directories( stereolabs_zed_cinderblock PUBLIC ${CUDA_INCLUDE_DIRS} )
		# Link CUDA runtime library for GPU interop features
		target_link_libraries( stereolabs_zed_cinderblock PUBLIC ${CUDA_LIBRARIES} )
		if(CUDA_CUDART_LIBRARY)
			target_link_libraries( stereolabs_zed_cinderblock PUBLIC ${CUDA_CUDART_LIBRARY} )
		endif()
	elseif(CUDAToolkit_FOUND)
		target_include_directories( stereolabs_zed_cinderblock PUBLIC ${CUDAToolkit_INCLUDE_DIRS} )
		# Link CUDA runtime library for GPU interop features
		target_link_libraries( stereolabs_zed_cinderblock PUBLIC CUDA::cudart )
	endif()

	# Link to cinder
	if( NOT TARGET cinder )
		include( "${CINDER_PATH}/proj/cmake/configure.cmake" )
		find_package( cinder REQUIRED PATHS
			"${CINDER_PATH}/${CINDER_LIB_DIRECTORY}"
			"$ENV{CINDER_PATH}/${CINDER_LIB_DIRECTORY}" )
	endif()
	target_link_libraries( stereolabs_zed_cinderblock PUBLIC cinder )

	message(STATUS "stereolabs_zed_cinderblock configured successfully")
endif()
